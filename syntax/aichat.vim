setlocal foldmethod=syntax

syntax match aichatRole "^>>> \%(system\|include\)"
syntax region aichatMessage transparent matchgroup=aichatRole
    \ start="^\%(>>> user\|<<< assistant\)"
    \ end="\n\ze\%(>>> \%(system\|include\|user\)\|<<< assistant\)" keepend
    \ contains=@aichatInline,aichatHeading,@aichatCodeBlocks,aichatReasonBlock

syntax cluster aichatInline contains=aichatEscape,aichatBold,aichatItalic,aichatCode,aichatMark
syntax match aichatEscape +\\[\\*_`=]+ contained
function! s:InlineRegion(group, start, end) abort
  " Escaped characters and delimiters inside a code span cannot close emphasis.
  let skip = '\\.\|`\@<!\(`\+\)`\@!.\{-}`\@<!\1`\@!'
  execute 'syntax region' a:group 'matchgroup=aichatDelimiter'
        \ 'start=/' . a:start . '/ skip=/' . skip . '/ end=/' . a:end . '/'
        \ 'oneline concealends contained contains=aichatEscape,aichatCode'
endfunction
call s:InlineRegion('aichatBold', '\*\@<!\*\*\ze[^*[:space:]]', '[^*[:space:]]\@<=\*\*\*\@!')
call s:InlineRegion('aichatBold', '\w\@<!__\ze[^_[:space:]]', '[^_[:space:]]\@<=__\w\@!')
call s:InlineRegion('aichatItalic', '\*\@<!\*\ze[^*[:space:]]', '[^*[:space:]]\@<=\*\*\@!')
call s:InlineRegion('aichatItalic', '\w\@<!_\ze[^_[:space:]]', '[^_[:space:]]\@<=_\w\@!')
call s:InlineRegion('aichatMark', '==\ze\S', '\S\@<===')
syntax region aichatCode matchgroup=aichatDelimiter
    \ start=/`\@<!\z(`\+\)`\@!/ end=/`\@<!\z1`\@!/ oneline concealends contained

syntax match aichatHeading "^ \{0,3}#\{1,6}\s\+.*$" contained contains=@aichatInline,aichatHeadingMarker
syntax match aichatHeadingMarker "^ \{0,3}#\{1,6}\s\+" contained conceal

call coc_ai#DefineCodeFence('aichatFence', '', 'NONE')
syntax sync fromstart

syntax region aichatReasonBlock
    \ start="^<think>$"
    \ end="^</think>$"
    \ contains=@NoSpell
    \ fold

highlight default link aichatRole      Comment
highlight default link aichatReasonBlock Comment
highlight default aichatBold term=bold cterm=bold gui=bold
highlight default aichatItalic term=italic cterm=italic gui=italic
highlight default link aichatMark Search
highlight default link aichatCode String
highlight default link aichatHeading Title
highlight default link aichatDelimiter Delimiter
