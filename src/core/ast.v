module core

// === ROOT ===

pub struct Document {
pub mut:
	children []BlockNode
}

// === BLOCK NODES ===

pub type BlockNode =
	HeadingNode |
	ParagraphNode |
	BlockquoteNode |
	ListNode |
	CodeBlockNode |
	HorizontalRuleNode |
	MetaNode |
	ConfigNode |
	HtmlBlockNode |
	ImageBlockNode

pub struct HeadingNode {
pub:
	level int
	children []InlineNode
}

pub struct ParagraphNode {
pub:
	children []InlineNode
}

pub struct BlockquoteNode {
pub:
	children []BlockNode
}

pub struct ListNode {
pub:
	items []ListItemNode
}

pub struct ListItemNode {
pub:
	level int
	children []InlineNode
	number int
}

pub struct CodeBlockNode {
pub:
	lang string
	content string
}

pub struct HorizontalRuleNode {}

pub struct MetaNode {
pub:
	data map[string]string
}

pub struct ConfigNode {
pub:
	data map[string]string
}

pub struct HtmlBlockNode {
pub:
	name		 string
	children []InlineNode
}

pub struct ImageBlockNode {
pub:
  image ImageNode
}

// === INLINE NODES ===

pub type InlineNode =
	TextNode |
	EmphasisNode |
	StrongNode |
	CodeSpanNode |
	LinkNode |
	ImageNode |
	VariableNode

pub struct TextNode {
pub:
	text 	 string
	is_raw bool
}

pub struct EmphasisNode {
pub:
	children []InlineNode
}

pub struct StrongNode {
pub:
	children []InlineNode
}

pub struct CodeSpanNode {
pub:
	text string
}

pub struct LinkNode {
pub:
	text []InlineNode
	url string
}

pub struct ImageNode {
pub:
	alt []InlineNode
	url string
}

pub struct VariableNode {
pub:
	name 		string
	is_html bool
}
