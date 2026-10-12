extends CodeEdit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	"""
	auto_brace_completion_enabled = true
	auto_brace_completion_highlight_matching = true
	#code_completion_enabled = true
	#code_completion_prefixes = [""]
	#delimiter_comments = ["//"]
	#delimiter_strings = ["' '", "\" \""]
	gutters_draw_bookmarks = false
	gutters_draw_breakpoints_gutter = false
	gutters_draw_executing_lines = false
	gutters_draw_fold_gutter = true
	gutters_draw_line_numbers = true
	gutters_line_numbers_min_digits = 3
	gutters_zero_pad_line_numbers = false
	indent_automatic = true
	indent_automatic_prefixes = [":", "{", "[", "("]
	indent_size = 4
	indent_use_spaces = false
	line_folding = true
	#line_length_guidelines = [1,2,3]
	add_comment_delimiter("//","",true)
	add_comment_delimiter("/*","*/",false)
	set_code_region_tags("{", "}")
	"""
	# I think there is a bug when using a pre-created CodeHighlighter resource as a SyntaxHighlighter.
	# The problem is that, even if you have a keyword_colors dictionary assigned it empties when you execute the app.
	# So I found a solution. If you add a new keyword_color to the dictionary manually, then it doesn't empty.
	# You can prove this by adding "print(syntax_highlighter.get_keyword_colors()".
	pass
