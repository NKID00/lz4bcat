use std::io::{Read, Result, Write};

use lz4bcat::{decompress, decompress_asm};

fn main() -> Result<()> {
    let mut buf = Vec::new();
    std::io::stdin().read_to_end(&mut buf)?;
    let compressed = buf.as_ptr();
    let compressed_len = buf.len() as u32;
    let mut output_buf = vec![0; 4 * 1024 * 1024];
    let output = output_buf.as_mut_ptr();
    let output_len = output_buf.len() as u32;
    let decompressed =
        unsafe { decompress_asm(compressed, compressed_len, output, output_len) } as usize;
    std::io::stdout().write_all(&output_buf[..decompressed])?;
    Ok(())
}
