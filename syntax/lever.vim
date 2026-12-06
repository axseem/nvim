" Vim syntax file for the Lever programming language (.lvr)
" Matches the 24 keywords + contextual modifiers + @builtins/@directives

if exists("b:current_syntax")
  finish
endif

" Comments (line and nested/block)
syn region leverLineComment start="//" end="$" contains=leverTodo,@Spell
syn region leverBlockComment start="/\*" end="\*/" contains=leverBlockComment,leverTodo,@Spell
syn keyword leverTodo contained TODO FIXME XXX NOTE HACK SAFETY

" Strings & characters
syn region leverString start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=leverEscape,@Spell
syn match leverEscape contained +\\\(x[0-9a-fA-F]\{2}\|u{[0-9a-fA-F]\+}\|[nrt0\\'"]\)+
syn match leverChar +'\\\(x[0-9a-fA-F]\{2}\|[nrt0\\'"]\)'+
syn match leverChar +'[^'\\]'+

" Numbers (hex, bin, oct, float, int with underscores)
syn match leverNumber +\<0x[0-9a-fA-F_]\+\>+
syn match leverNumber +\<0b[01_]\+\>+
syn match leverNumber +\<0o[0-7_]\+\>+
syn match leverNumber +\<[0-9][0-9_]*\(\.[0-9][0-9_]*\)\?\([eE][+-]\?[0-9_]\+\)\?\>+

" Attributes, directives & intrinsics (@repr, @tail, @depth, @size_of, @simd, ...)
syn match leverAttribute +@[a-zA-Z_][a-zA-Z0-9_]*+
syn match leverAttrTag +@\[[^\]]\+\]+

" Core 24 keywords
syn keyword leverKeyword fn struct enum const import return if else match for in while break continue
syn keyword leverKeyword defer errdefer try mut take read pub opaque unsafe comptime
" Contextual keywords & qualifiers
syn keyword leverModifier plain pod linear once stored invariant as self Self

" Booleans & built-in constants
syn keyword leverBoolean true false

" Primitive & built-in types
syn keyword leverType i8 i16 i32 i64 isize u8 u16 u32 u64 usize f32 f64 bool void Type
syn keyword leverType Option Result List Box Slice Cell Ptr MutPtr

" Enum variant literals (.Some, .None, .Ok, .Err, .MyVariant)
syn match leverVariant +\.[A-Z][a-zA-Z0-9_]*\>+

" Declarations (foo :: fn, Type.method :: fn, Foo :: struct)
syn match leverDeclName +\<[a-zA-Z_][a-zA-Z0-9_]*\(\.[a-zA-Z_][a-zA-Z0-9_]*\)\?\ze\s*\(\[[^\]]*\]\)\?\s*::+
syn match leverOperator /::\|:=\|=>\|->\|+%\|-%\|\*%\|==\|!=\|<=\|>=\|&&\|||\|\.\./

" Function calls
syn match leverFunction +\<[a-z_][a-zA-Z0-9_]*\ze(+
syn match leverTypeName +\<[A-Z][a-zA-Z0-9_]*\>+

hi def link leverLineComment  Comment
hi def link leverBlockComment Comment
hi def link leverTodo         Todo
hi def link leverString       String
hi def link leverEscape       SpecialChar
hi def link leverChar         Character
hi def link leverNumber       Number
hi def link leverAttribute    PreProc
hi def link leverAttrTag      PreProc
hi def link leverKeyword      Keyword
hi def link leverModifier     StorageClass
hi def link leverBoolean      Boolean
hi def link leverType         Type
hi def link leverTypeName     Type
hi def link leverVariant      Constant
hi def link leverDeclName     Function
hi def link leverFunction     Function
hi def link leverOperator     Operator

let b:current_syntax = "lever"
