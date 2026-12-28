include!("rt.rs");

use std::mem::{align_of, offset_of, size_of};

fn packet(id: u64, x: f64, tag: Shape_Tag, px: f32, py: f32) -> Packet {
    Packet { id, x, tag: Shape { tag }, p: Vec2 { x: px, y: py } }
}

fn row(index: usize, phase: &str, packet: &Packet) {
    println!(
        "{index}|{phase}|id={:016x}|x={:016x}|tag={}|p.x={:08x}|p.y={:08x}",
        packet.id, packet.x.to_bits(), packet.tag.tag as u32,
        packet.p.x.to_bits(), packet.p.y.to_bits(),
    );
}

fn main() {
    use Shape_Tag::{Shape_Circle as Circle, Shape_Square as Square};
    println!("packet-roundtrip-v1|rust");
    let p = offset_of!(Packet, p);
    let px = offset_of!(Vec2, x);
    let py = offset_of!(Vec2, y);
    println!(
        concat!(
            "layout|Packet={}/{}|id={}|x={}|tag={}|p={}|p.x={}|p.y={}",
            "|Vec2={}/{}|Vec2.x={}|Vec2.y={}|Shape={}/{}|Shape.tag={}|Circle={}|Square={}",
        ),
        size_of::<Packet>(), align_of::<Packet>(), offset_of!(Packet, id),
        offset_of!(Packet, x), offset_of!(Packet, tag), p, p + px, p + py,
        size_of::<Vec2>(), align_of::<Vec2>(), px, py,
        size_of::<Shape>(), align_of::<Shape>(), offset_of!(Shape, tag),
        Circle as u32, Square as u32,
    );
    let cases = [
        packet(4, 1.5, Circle, 3.0, 4.0),
        packet(4_294_967_315, -2.25, Square, -7.5, 0.5),
        packet(u64::MAX - 1, 0.0, Square, -0.0, 0.0),
        packet(0, -0.0, Circle, 0.5, -1.0),
    ];
    for (index, input) in cases.iter().enumerate() {
        row(index, "before", input);
        // The generated repr(C) Packet is Copy and bump takes it by value.
        let result = unsafe { flow_export_bump(*input) };
        row(index, "after", input);
        row(index, "result", &result);
    }
    println!("end|rust");
}
