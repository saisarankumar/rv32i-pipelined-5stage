#!/usr/bin/env python3
import sys

def bin_to_hex(bin_filename, hex_filename):
    with open(bin_filename, "rb") as f:
        data = f.read()

    # Pad with zeros to 4-byte boundary
    remainder = len(data) % 4
    if remainder != 0:
        data += b"\x00" * (4 - remainder)

    with open(hex_filename, "w") as f:
        for i in range(0, len(data), 4):
            word = data[i:i+4]
            # Little-endian 32-bit word -> 8-character hex string
            hex_word = f"{word[3]:02x}{word[2]:02x}{word[1]:02x}{word[0]:02x}\n"
            f.write(hex_word)

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 bin2hex.py <input.bin> <output.hex>")
        sys.exit(1)
    bin_to_hex(sys.argv[1], sys.argv[2])
