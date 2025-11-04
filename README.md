# lz4bcat

lz4 block decoder implementation in RISC-V assembly.

Compress file into lz4 block: `./lz4b.sh <file>` (emits `<file>.lz4b` and temporary `<file>.lz4`, maximum input size is 4MiB)

Run tests: `./test.sh`

## License

Distributed under GPL-3.0-or-later.

<sub>
Copyright (C) 2025 NKID00 <br>
This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version. <br>
This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more details. <br>
You should have received a copy of the GNU General Public License along with this program.  If not, see &le;https://www.gnu.org/licenses/&gt;.
</sub>