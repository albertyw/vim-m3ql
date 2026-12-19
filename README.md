# vim-m3ql

[![Build Status](https://drone.albertyw.com/api/badges/albertyw/vim-m3ql/status.svg)](https://drone.albertyw.com/albertyw/vim-m3ql)

Vim syntax highlighting for [M3](https://m3db.io/)'s query language (M3QL).

![Vim-M3QL Example](/screenshot.png)

## Installation
I recommend using Vim 8 or later, which includes a native third-party package handler.  If you're using Vim 8 or later, install this package with:

```bash
mkdir -p ~/.vim/pack/$YOUR_DIRECTORY/start/
cd ~/.vim/pack/$YOUR_DIRECTORY/start/
git clone https://github.com/albertyw/vim-m3ql.git
# or, with SSH: git clone git@github.com:albertyw/vim-m3ql.git
```

For Neovim, use `~/.local/share/nvim/site/pack/$YOUR_DIRECTORY/start/` instead.

## M3QL References
 - M3 is from https://github.com/m3db/m3
 - The M3QL parsing expression grammar (PEG) is [defined by M3](https://github.com/m3db/m3/blob/master/src/query/parser/m3ql/grammar.peg)
 - M3QL defines [a list of supported functions](https://github.com/m3db/m3/blob/master/site/content/architecture/m3query/functions.md)

## Testing

Vimscript is linted by [vint](https://github.com/Vimjas/vint):

```bash
vint */*.vim
```

Syntax highlighting is tested by running Vim headlessly:

```bash
vim -Nu NONE -i NONE -es -S test/run.vim
```
