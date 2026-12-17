" Syntax tests for vim-m3ql
" Run with: vim -Nu NONE -i NONE -es -S test/run.vim

let s:root = expand('<sfile>:p:h:h')
" Only load this plugin and Vim's own runtime, not user config like ~/.vim
let &runtimepath = s:root . ',' . $VIMRUNTIME
filetype on
syntax on

" Assert that every character of the first occurrence of needle in text is
" highlighted with the syntax group expected ('' for no highlighting).
" Each case gets a fresh buffer so syntax state cannot leak between cases.
function! s:Check(expected, text, needle) abort
    enew!
    setlocal bufhidden=wipe filetype=m3ql
    call setline(1, a:text)
    let l:start = stridx(a:text, a:needle)
    if l:start < 0
        call add(v:errors, printf('%s: needle %s not found', string(a:text), string(a:needle)))
        return
    endif
    for l:col in range(l:start + 1, l:start + len(a:needle))
        let l:actual = synIDattr(synID(1, l:col, 1), 'name')
        call assert_equal(a:expected, l:actual, printf('%s at col %d of %s', string(a:needle), l:col, string(a:text)))
    endfor
endfunction

" Filetype detection
execute 'edit' fnameescape(tempname() . '.m3ql')
call assert_equal('m3ql', &filetype)
call assert_equal('m3ql', get(b:, 'current_syntax', ''))

" Functions
call s:Check('m3qlFunction', 'fetch name:requests', 'fetch')
call s:Check('m3qlFunction', 'fetch name:requests | sumSeries', 'sumSeries')
call s:Check('m3qlFunction', 'fetch name:requests | transformNull 0 | gt 5', 'transformNull')
call s:Check('m3qlFunction', 'fetch name:requests | transformNull 0 | gt 5', 'gt')
call s:Check('m3qlFunction', 'fetch name:x | eq 5', 'eq')
call s:Check('m3qlFunction', 'fetch name:requests | aliasByTags name', 'aliasByTags')

" Operator functions
call s:Check('m3qlOperator', 'fetch name:x | == 5', '==')
call s:Check('m3qlOperator', 'fetch name:x | != 5', '!=')
call s:Check('m3qlOperator', 'fetch name:x | >= 5', '>=')
call s:Check('m3qlOperator', 'fetch name:x | > 5', '>')
call s:Check('m3qlOperator', 'fetch name:x | <= 5', '<=')
call s:Check('m3qlOperator', 'fetch name:x | < 5', '<')

" Function names only match whole words, case sensitively
call s:Check('', 'fetch name:requests | sumSeriesX', 'sumSeriesX')
call s:Check('', 'fetch name:requests | SumSeries', 'SumSeries')

" Tag names, plain values, and macro names are not highlighted
call s:Check('', 'fetch name:requests', 'name')
call s:Check('', 'fetch name:requests', 'requests')
call s:Check('', 'identifier=(fetch name:requests)', 'identifier')

" Special characters
call s:Check('m3qlSpecial', 'identifier=(fetch name:requests)', '=')
call s:Check('m3qlSpecial', 'identifier=(fetch name:requests)', '(')
call s:Check('m3qlSpecial', 'identifier=(fetch name:requests)', ')')

" Strings
call s:Check('m3qlString', 'fetch name:x | alias "a # b sumSeries"', '"a # b sumSeries"')
call s:Check('m3qlString', 'fetch name:x | alias ""', '""')
call s:Check('m3qlFunction', 'fetch name:x | alias "a" | sumSeries', 'sumSeries')
call s:Check('m3qlComment', 'fetch name:x # "a"', '# "a"')

" Comments
call s:Check('m3qlComment', '# a comment fetch sumSeries', '# a comment fetch sumSeries')
call s:Check('m3qlComment', 'fetch name:requests # trailing', '# trailing')
call s:Check('m3qlTodo', '# TODO fix this', 'TODO')
call s:Check('m3qlTodo', '# FIXME fix this', 'FIXME')
call s:Check('m3qlTodo', '# XXX fix this', 'XXX')
call s:Check('m3qlTodo', '# NOTE fix this', 'NOTE')
call s:Check('', 'TODO', 'TODO')

if empty(v:errors)
    qall!
endif
call writefile(v:errors, '/dev/stderr')
cquit!
