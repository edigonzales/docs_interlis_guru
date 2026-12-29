require 'asciidoctor-pdf'

module HandbookPDF
  # Preserve Unicode labels such as Q₀ and use the same faces on CI and macOS.
  def init_pdf(doc)
    super
    font_families['arial'] = font_families['sans-serif'] = font_families['Source Sans 3']
    font_families['monospace'] = font_families['DotMatrix Mono']
  end

  # Only the bold labels in the preface use the heading typeface.
  def convert_inline_quoted(node)
    markup = super
    if node.type == :strong && node.parent.parent&.context == :section && node.parent.parent.sectname == 'preface'
      %(<font name="Source Sans 3">#{markup}</font>)
    else
      markup
    end
  end

  def convert_sidebar(node)
    return super unless node.has_role? 'keypoint'
    handbook_rule(node, '4C8FBA')
  end

  def convert_admonition(node)
    color = %w[warning caution].include?(node.attr('name')) ? 'D32626' : '4C8FBA'
    handbook_rule(node, color, node.caption)
  end

  def handbook_rule(node, color, label = nil)
    arrange_block node do |extent|
      add_dest_for_block node if node.id
      if extent
        float do
          extent.each_page do |first, last|
            advance_page unless first
            height = cursor - (last ? last.cursor : 0)
            bounding_box [bounds.left, cursor], width: bounds.width, height: height do
              stroke_vertical_rule color, line_width: 2, at: 1
            end
          end
        end
      end
      pad_box [3, 0, 3, 13], node do
        font('Source Sans 3', style: :bold, size: @theme.base_font_size) { text label, color: color } if label
        traverse node
      end
    end
    theme_margin :block, :bottom, (next_enclosed_block node)
  end
end
Asciidoctor::PDF::Converter.prepend HandbookPDF
