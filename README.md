# csv.nvim

Inspect, select, align, and sort delimited text in Neovim. Each command reads the current buffer, including unsaved edits, and opens the result in a horizontal scratch split. The source stays unchanged. Close the split with `:q` to discard the result, or use `:w path/to/result.csv` to save a copy.

Written in Lua. No shell commands, temporary files, or external dependencies.

## Installation

Add this spec to your [lazy.nvim](https://github.com/folke/lazy.nvim) plugin list:

```lua
{ "splitnines/csv.nvim" },
```

For local development, use the checkout instead:

```lua
{ dir = vim.fn.expand("~/projects/csv.nvim") },
```

No `setup()` call is needed. If migrating from the original `init.lua` utilities, remove the `CSV / TSV utilities` block so the commands are defined only once.

## Commands

Columns are numbered from 1. Run `:CSVColumns` to see the header fields in order; the line number in that split is the column number. Return to the data buffer before running another command on the original data.

| Command | Result |
| --- | --- |
| `:CSVColumns` | One line per header field, including empty fields |
| `:CSVSelect 3,1,5` | Only the requested columns, in the specified order |
| `:CSVAlign` | A space-padded table for viewing, not delimited data |
| `:CSVSortNum 2` | Numeric sort, lowest first |
| `:CSVSortNumRev 2` | Numeric sort, highest first |
| `:CSVSortAlpha 1` | Case-sensitive text sort, ascending |
| `:CSVSortAlphaRev 1` | Case-sensitive text sort, descending |

The first line is the header. Delimiter detection checks for a tab, then a semicolon, then defaults to a comma. Double-quoted fields can contain delimiters and escaped quotes (`""`). Each record must fit on one line.

Sorts keep the header first and preserve the original order of equal keys. Numeric sorts use Lua's `tonumber` and treat missing or nonnumeric values as zero. Text sorts use Lua string ordering, not locale-aware `sort` rules.

## Tests

From the repository root:

```sh
nvim --headless -u NONE -l tests/commands.lua
```

## License

[MIT](LICENSE)
