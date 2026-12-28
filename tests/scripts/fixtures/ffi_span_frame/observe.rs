include!("span.rs");

fn snapshot(phase: &str, value: i32, words: &[i32; 8]) {
    print!("{phase}|{value}");
    for word in words {
        print!("|{word}");
    }
    println!();
}

fn observe(offset: usize, len: i32, fill: i32) {
    let mut words = [101, -9, 2, 17, -6, 5, -203, 307];
    assert!(offset < words.len() && len >= 0 && len as usize <= words.len() - offset);
    println!("case|{offset}|{len}|{fill}");
    snapshot("before", 0, &words);
    // No Rust reference to the backing array is live across the call.
    let sum = unsafe {
        flow_export_sum_span(FlowSpan { data: words.as_mut_ptr().add(offset), len })
    };
    snapshot("pre-sum", sum, &words);
    unsafe {
        flow_export_fill_span(FlowSpan { data: words.as_mut_ptr().add(offset), len }, fill);
    }
    snapshot("post-fill", fill, &words);
    let sum = unsafe {
        flow_export_sum_span(FlowSpan { data: words.as_mut_ptr().add(offset), len })
    };
    snapshot("post-sum", sum, &words);
}

fn main() {
    println!("span-frame-v1|rust");
    observe(3, 0, 23);
    observe(4, 1, -13);
    observe(3, 2, 29);
    observe(1, 4, 7);
    println!("end|rust");
}
