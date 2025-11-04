#![no_std]

use core::{arch::naked_asm, ptr::{slice_from_raw_parts, slice_from_raw_parts_mut}};

/// Returns decompressed size. No checks on invalid input. Panics if output buffer overflows.
#[inline(always)]
fn decompress_inner(compressed: &[u8], output: &mut [u8]) -> usize {
    let mut input_pos = 0;
    let mut output_pos = 0;
    loop {
        let token = compressed[input_pos];
        let mut literal_len: usize = (token >> 4) as usize;
        let mut match_len: usize = (token & 0xf) as usize + 4;
        input_pos += 1;
        if literal_len == 15 {
            while compressed[input_pos] == 255 {
                literal_len += 255;
                input_pos += 1;
            }
            literal_len += compressed[input_pos] as usize;
            input_pos += 1;
        }
        if literal_len > 0 {
            output[output_pos..(output_pos + literal_len)]
                .copy_from_slice(&compressed[input_pos..(input_pos + literal_len)]);
            input_pos += literal_len;
            output_pos += literal_len;
        }
        if input_pos >= compressed.len() {
            break;
        }
        let offset: usize =
            (compressed[input_pos] as usize) + ((compressed[input_pos + 1] as usize) << 8);
        input_pos += 2;
        if match_len == 19 {
            while compressed[input_pos] == 255 {
                match_len += 255;
                input_pos += 1;
            }
            match_len += compressed[input_pos] as usize;
            input_pos += 1;
        }
        for i in 0..match_len {
            output[output_pos + i] = output[output_pos - offset + i];
        }
        output_pos += match_len;
    }
    output_pos
}

/// Returns decompressed size. No checks on invalid input. Panics if output buffer overflows.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn decompress(
    compressed: *const u8,
    compressed_len: u32,
    output: *mut u8,
    output_len: u32,
) -> u32 {
    let compressed = slice_from_raw_parts(compressed, compressed_len as usize);
    let compressed = unsafe { &*compressed };
    let output = slice_from_raw_parts_mut(output, output_len as usize);
    let output = unsafe { &mut *output };
    decompress_inner(compressed, output) as u32
}

/// Returns decompressed size. No checks on invalid input. Undefined behavior if output buffer overflows.
#[unsafe(no_mangle)]
#[unsafe(naked)]
pub unsafe extern "C" fn decompress_asm(
    compressed: *const u8,
    compressed_len: u32,
    output: *mut u8,
    output_len: u32,
) -> usize {
    naked_asm!(include_str!("lz4bcat.s"))
}
