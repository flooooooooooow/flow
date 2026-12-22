// The emitted Rust bindings supply the ABI declaration under test.
include!("bindings.rs");

use std::cell::RefCell;
use std::ffi::c_void;
type Callback = unsafe extern "C" fn(i32) -> i32;

struct Ledger {
    phase: &'static str,
    entry_phase: &'static str,
    picks: u32,
    entries: u32,
    tag: char,
    arg: i32,
    result: i32,
}

thread_local! {
    static LEDGER: RefCell<Ledger> = const { RefCell::new(Ledger {
        phase: "-", entry_phase: "-", picks: 0, entries: 0, tag: '-', arg: 0, result: 0,
    }) };
}

fn entered(tag: char, value: i32) -> i32 {
    LEDGER.with_borrow_mut(|ledger| {
        ledger.entries += 1;
        ledger.tag = tag;
        ledger.arg = value;
        ledger.entry_phase = ledger.phase;
        ledger.result = 42;
        ledger.result
    })
}

unsafe extern "C" fn callback_a(value: i32) -> i32 {
    entered('A', value)
}

unsafe extern "C" fn callback_b(value: i32) -> i32 {
    entered('B', value)
}

fn address(callback: Callback) -> *mut c_void {
    callback as *mut c_void
}

fn snapshot(
    name: char, when: &str, input: *mut c_void, output: *mut c_void,
    has_output: char, caller_result: i32,
) {
    LEDGER.with_borrow(|ledger| {
        println!(
            "snap|{name}|{when}|{:x}|{has_output}|{:x}|{}|{}|{}|{}|{}|{}|{caller_result}",
            input as usize, output as usize, ledger.picks, ledger.entries,
            ledger.tag, ledger.arg, ledger.entry_phase, ledger.result,
        );
    });
}

fn trace(name: char, callback: Option<Callback>) {
    let input = callback.map_or(std::ptr::null_mut(), address);
    LEDGER.with_borrow_mut(|ledger| *ledger = Ledger {
        phase: "-", entry_phase: "-", picks: 0, entries: 0, tag: '-', arg: 0, result: 0,
    });
    snapshot(name, "pre", input, std::ptr::null_mut(), 'n', 0);

    LEDGER.with_borrow_mut(|ledger| {
        ledger.phase = "pick";
        ledger.picks += 1;
    });
    let output = unsafe { flow_export_pick(callback) };
    snapshot(name, "post-pick", input, output, 'y', 0);

    LEDGER.with_borrow_mut(|ledger| ledger.phase = "caller");
    let mut caller_result = 0;
    if !input.is_null() && output == input {
        // Same representation as the matched live input on this native ABI.
        let returned: Callback = unsafe { std::mem::transmute(output) };
        caller_result = unsafe { returned(21) };
    }
    snapshot(name, "post-call", input, output, 'y', caller_result);
}

fn main() {
    println!("lane|rust|{:x}|{:x}", address(callback_a) as usize, address(callback_b) as usize);
    trace('A', Some(callback_a));
    trace('B', Some(callback_b));
    trace('N', None);
    println!("end|rust");
}
