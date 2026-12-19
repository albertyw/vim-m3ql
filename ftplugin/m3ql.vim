" Vim filetype plugin for M3QL
" Language: M3 Query Language
" Maintainer: Albert Wang

if exists('b:did_ftplugin')
    finish
endif
let b:did_ftplugin = 1

setlocal commentstring=#\ %s
setlocal comments=:#

let b:undo_ftplugin = 'setlocal commentstring< comments<'
