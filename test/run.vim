" Syntax tests for vim-m3ql
" Run with: vim -Nu NONE -i NONE -es -S test/run.vim

let s:root = expand('<sfile>:p:h:h')
" Only load this plugin and Vim's own runtime, not user config like ~/.vim
let &runtimepath = s:root . ',' . $VIMRUNTIME
filetype plugin on
syntax on

" Assert that every character of the nth (default first) occurrence of needle
" in text is highlighted with the syntax group expected ('' for no
" highlighting).  text is a string or a list of lines.
" Each case gets a fresh buffer so syntax state cannot leak between cases.
function! s:Check(expected, text, needle, ...) abort
    let l:lines = type(a:text) == type([]) ? a:text : [a:text]
    let l:remaining = get(a:, 1, 1)
    enew!
    setlocal bufhidden=wipe filetype=m3ql
    call setline(1, l:lines)
    for l:lnum in range(1, len(l:lines))
        let l:start = stridx(l:lines[l:lnum - 1], a:needle)
        while l:start >= 0
            let l:remaining -= 1
            if l:remaining == 0
                for l:col in range(l:start + 1, l:start + len(a:needle))
                    let l:actual = synIDattr(synID(l:lnum, l:col, 1), 'name')
                    call assert_equal(a:expected, l:actual, printf('%s at %d:%d of %s', string(a:needle), l:lnum, l:col, string(a:text)))
                endfor
                return
            endif
            let l:start = stridx(l:lines[l:lnum - 1], a:needle, l:start + 1)
        endwhile
    endfor
    call add(v:errors, printf('%s: needle %s not found', string(a:text), string(a:needle)))
endfunction

" Filetype detection
execute 'edit' fnameescape(tempname() . '.m3ql')
call assert_equal('m3ql', &filetype)
call assert_equal('m3ql', get(b:, 'current_syntax', ''))

" Filetype plugin
call assert_equal('# %s', &l:commentstring)
call assert_equal(':#', &l:comments)
setlocal filetype=
call assert_notequal('# %s', &l:commentstring)
call assert_notequal(':#', &l:comments)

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
call s:Check('', 'fetch name:x | sum.rate', 'sum.rate')
call s:Check('', 'fetch name:x | max-foo', 'max-foo')
call s:Check('', 'fetch name:x | sum/foo', 'sum/foo')
call s:Check('', 'fetch name:x | sum\foo', 'sum\foo')
call s:Check('m3qlFunction', 'fetch name:x|sum', 'sum')

" Functions are recognized wherever an expression can start
call s:Check('m3qlFunction', '  fetch name:x', 'fetch')
call s:Check('m3qlFunction', 'fetch name:x | asPercent (fetch name:y)', 'fetch', 2)
call s:Check('m3qlFunction', 'm=sumSeries; fetch name:x | m', 'sumSeries')
call s:Check('m3qlFunction', 'm=(fetch name:x);fetch name:y', 'fetch', 2)
call s:Check('m3qlFunction', ['fetch name:x', '  | sumSeries'], 'sumSeries')
call s:Check('m3qlFunction', ['fetch name:x |', '  sumSeries'], 'sumSeries')
call s:Check('m3qlOperator', 'fetch name:x|>=5', '>=')

" Function names elsewhere are not highlighted
call s:Check('', 'fetch name:count', 'count')
call s:Check('', 'fetch name:x.count', 'count')
call s:Check('', 'fetch name:x | alias fetch', 'fetch', 2)
call s:Check('', 'fetch name:x | sort max', 'max')
call s:Check('', 'fetch name:x | alias a<b', '<')
call s:Check('', 'fetch name:x | alias a>=b', '>')
call s:Check('', 'fetch name:x | == count', 'count')
call s:Check('', 'fetch name:x | != max', 'max')
call s:Check('', 'fetch name:x | <= sum', 'sum')
call s:Check('m3qlFunction', 'm =sumSeries; fetch name:x | m', 'sumSeries')
call s:Check('m3qlKeywordArgument', 'fetch count:x', 'count')

" Keyword argument names
call s:Check('m3qlKeywordArgument', 'fetch name:requests', 'name')
call s:Check('m3qlKeywordArgument', 'fetch service.name:x', 'service.name')
call s:Check('m3qlKeywordArgument', 'fetch name : x', 'name')
call s:Check('m3qlKeywordArgument', ['fetch name:x', '  type:y'], 'type')
call s:Check('m3qlKeywordArgument', 'fetch true:x', 'true')
call s:Check('m3qlKeywordArgument', 'fetch false :x', 'false')
call s:Check('', 'fetch name:x | aliasByTags name', 'name', 2)

" Plain values and macro names are not highlighted
call s:Check('', 'fetch name:requests', 'requests')
call s:Check('', 'identifier=(fetch name:requests)', 'identifier')
call s:Check('', 'fetch name:a\b', 'a\b')

" Special characters
call s:Check('m3qlSpecial', 'identifier=(fetch name:requests)', '=')
call s:Check('m3qlSpecial', 'identifier=(fetch name:requests)', '(')
call s:Check('m3qlSpecial', 'identifier=(fetch name:requests)', ')')
call s:Check('m3qlSpecial', 'fetch name:x | sumSeries', '|')
call s:Check('m3qlSpecial', 'm=(fetch name:x); m', ';')
call s:Check('m3qlSpecial', 'fetch name:x', ':')

" Numbers
call s:Check('m3qlNumber', 'fetch name:x | transformNull 0', '0')
call s:Check('m3qlNumber', 'fetch name:x | gt 12.5', '12.5')
call s:Check('m3qlNumber', 'fetch name:x | gt .5', '.5')
call s:Check('m3qlNumber', 'fetch name:x | gt -3', '-3')
call s:Check('m3qlNumber', 'fetch name:x | head limit:10', '10')
call s:Check('m3qlNumber', 'fetch name:x | >=5', '5')
call s:Check('m3qlNumber', 'fetch name:x |==5', '5')
call s:Check('m3qlNumber', 'fetch name:x | <-1.5', '-1.5')
call s:Check('', 'fetch name:value1', '1')
call s:Check('', 'fetch name:1abc', '1')
call s:Check('', 'fetch name:5*', '5')
call s:Check('', 'fetch name:a-1', '-1')
call s:Check('', 'fetch name:1.2.3', '1.2.3')

" Booleans
call s:Check('m3qlBoolean', 'fetch name:x | showTags true', 'true')
call s:Check('m3qlBoolean', 'fetch name:x | showTags names:false', 'false')
call s:Check('m3qlBoolean', 'fetch name:x | ==true', 'true')
call s:Check('', 'fetch name:trueish', 'trueish')
call s:Check('', 'fetch name:x.true', 'true')

" Strings
call s:Check('m3qlString', 'fetch name:x | alias "a # b sumSeries"', '"a # b sumSeries"')
call s:Check('m3qlString', 'fetch name:x | alias ""', '""')
call s:Check('m3qlFunction', 'fetch name:x | alias "a" | sumSeries', 'sumSeries')
call s:Check('m3qlComment', 'fetch name:x # "a"', '# "a"')
call s:Check('m3qlString', ['fetch name:x | alias "a', 'b # c"', 'sumSeries'], 'b # c"')
call s:Check('m3qlFunction', ['fetch name:x | alias "a', 'b # c"', 'sumSeries'], 'sumSeries')

" Comments
call s:Check('m3qlComment', '# a comment fetch sumSeries', '# a comment fetch sumSeries')
call s:Check('m3qlComment', 'fetch name:requests # trailing', '# trailing')
call s:Check('m3qlTodo', '# TODO fix this', 'TODO')
call s:Check('m3qlTodo', '# FIXME fix this', 'FIXME')
call s:Check('m3qlTodo', '# XXX fix this', 'XXX')
call s:Check('m3qlTodo', '# NOTE fix this', 'NOTE')
call s:Check('m3qlTodo', '# NOTE.', 'NOTE')
call s:Check('m3qlTodo', '# TODO-123', 'TODO')
call s:Check('', 'TODO', 'TODO')

if empty(v:errors)
    qall!
endif
call writefile(v:errors, '/dev/stderr')
cquit!
