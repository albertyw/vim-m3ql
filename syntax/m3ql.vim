" Vim syntax file for M3QL
" Language: M3 Query Language
" Maintainer: Albert Wang

if exists('b:current_syntax')
    finish
endif

let s:cpoptions_save = &cpoptions
set cpoptions&vim

" M3QL Functions
" Copied from https://github.com/m3db/m3/blob/master/site/content/architecture/m3query/functions.md
syn keyword m3qlFunction contained
    \ abs
    \ absolute
    \ alias
    \ aliasByTags
    \ aliasByBucket
    \ aliasByHistogramBucket
    \ anomalies
    \ asPercent
    \ avg
    \ averageSeries
    \ changed
    \ constantLine
    \ count
    \ derivative
    \ diff
    \ divideSeries
    \ eq
    \ ne
    \ excludeByTag
    \ execute
    \ exec
    \ fallbackSeries
    \ fetch
    \ ge
    \ gt
    \ head
    \ histogramCDF
    \ histogramPercentile
    \ identity
    \ integral
    \ intersect
    \ isNonNull
    \ jainCP
    \ keepLastValue
    \ le
    \ logarithm
    \ lt
    \ max
    \ maxSeries
    \ min
    \ minSeries
    \ moving
    \ multiply
    \ multiplySeries
    \ nonNegativeDerivative
    \ nPercentile
    \ offset
    \ percentileOfSeries
    \ perSecond
    \ promHistogramPercentile
    \ range
    \ removeAbovePercentile
    \ removeBelowPercentile
    \ removeAboveValue
    \ removeBelowValue
    \ removeEmpty
    \ scale
    \ scaleToSeconds
    \ setDiff
    \ showAnomalyThresholds
    \ showTags
    \ sort
    \ sortSeries
    \ stdev
    \ sqrt
    \ squareRoot
    \ summarize
    \ sum
    \ sumSeries
    \ sustain
    \ sustainedAbove
    \ sustainedBelow
    \ tail
    \ timeshift
    \ timestamp
    \ transformNull

syn keyword m3qlTodo contained TODO FIXME XXX NOTE

" Matches
syn match m3qlSpecial '[=()|;:]'
" Functions are only recognized where an expression can start: at the start
" of a line, or after a pipe, open parenthesis, macro definition, or semicolon.
" The = of an operator like == or >= does not start an expression.
" The word must not continue with other IdentifierChars, as in sum.rate
syn match m3qlCall '\%(\%(^\|[|(;]\|\%(^\|[^=!<>]\)=\)\s*\)\@<=\k\+\%(\k\|[.\-/\\]\)\@!' transparent contains=m3qlFunction
" Operator functions, from OperatorSymbols in grammar.peg
syn match m3qlOperator '\%(\%(^\|[|(=;]\)\s*\)\@<=\%(<=\|<\|==\|!=\|>=\|>\)'
" Numbers and booleans are separate tokens, not parts of patterns like value1
" or glob patterns like 5*; see Number, Boolean, and PatternChars in grammar.peg.
" They can directly follow an operator, as in >=5
syn match m3qlNumber '\%(^\|[[:space:]:(<>=]\)\@<=-\=\%(\d*\.\)\=\d\+\%([[:alnum:]_.\-/\\{}\[\]*?,^$]\)\@!'
syn match m3qlBoolean '\%(^\|[[:space:]:(<>=]\)\@<=\%(true\|false\)\%([[:alnum:]_.\-/\\{}\[\]*?,^$]\)\@!'
" Keyword argument names, from KeywordSpecifier in grammar.peg.  Defined after
" booleans so that it wins for true: and false:
syn match m3qlKeywordArgument '\%(^\|[[:space:](]\)\@<=[[:alpha:]_][[:alnum:]_.\-/\\]*\ze\s*:'

" Regions
syn match m3qlComment "#.*$" contains=m3qlTodo
syn region m3qlString start='"' end='"'

" Strings can span lines and M3QL files are small, so parse from the start
syn sync fromstart

" Set syntax
let b:current_syntax = 'm3ql'

" Apply semantics
hi def link m3qlFunction Statement
hi def link m3qlOperator Statement
hi def link m3qlKeywordArgument Identifier
hi def link m3qlNumber Number
hi def link m3qlBoolean Boolean
hi def link m3qlComment Comment
hi def link m3qlString String
hi def link m3qlTodo Todo
hi def link m3qlSpecial Special

let &cpoptions = s:cpoptions_save
unlet s:cpoptions_save
