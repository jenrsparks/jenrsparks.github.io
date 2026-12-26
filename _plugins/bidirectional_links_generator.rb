# frozen_string_literal: true
module WikiLinks
  PATTERN = /\[\[([^\]|]+)(?:\|([^\]]+))?\]\]/

  def self.resolve(target, documents)
    documents.find do |document|
      filename = Regexp.escape(File.basename(document.basename, File.extname(document.basename)))
        .gsub('\_', '[ _]').gsub('\-', '[ -]')
      title = document.data['title']
      target.match?(/\A#{filename}\z/i) || (title && target.casecmp?(title))
    end
  end

  def self.targets(value, documents)
    case value
    when String
      value.scan(PATTERN).filter_map { |target, _label| resolve(target, documents) }
    when Array
      value.flat_map { |item| targets(item, documents) }
    when Hash
      value.flat_map { |_key, item| targets(item, documents) }
    else
      []
    end
  end
end

module WikiLinkFilters
  def wiki_link(value)
    site = @context.registers[:site]
    match = value.to_s.match(/\A#{WikiLinks::PATTERN}\z/)
    target = match ? match[1] : value.to_s
    documents = site.collections['notes'].docs + site.pages
    document = WikiLinks.resolve(target, documents)
    label = match ? (match[2] || target) : (document&.data&.[]('title') || target)
    { 'label' => label, 'url' => document&.url }
  end
end

Liquid::Template.register_filter(WikiLinkFilters)

class BidirectionalLinksGenerator < Jekyll::Generator
  def generate(site)
    graph_nodes = []
    graph_edges = []

    all_notes = site.collections['notes'].docs
    all_pages = site.pages

    all_docs = all_notes + all_pages
    metadata_links = all_notes.to_h do |note|
      [note, WikiLinks.targets(note.data.reject { |key, _value| key == 'backlinks' }, all_docs)]
    end

    link_extension = !!site.config["use_html_extension"] ? '.html' : ''

    # Convert all Wiki/Roam-style double-bracket link syntax to plain HTML
    # anchor tag elements (<a>) with "internal-link" CSS class
    all_docs.each do |current_note|
      current_note.content.gsub!(WikiLinks::PATTERN) do |wiki_link|
        target = Regexp.last_match(1)
        label = Regexp.last_match(2) || target
        linked_note = WikiLinks.resolve(target, all_docs)
        if linked_note
          "<a class='internal-link' href='#{site.baseurl}#{linked_note.url}#{link_extension}'>#{label}</a>"
        else
          wiki_link
        end
      end

      # At this point, all remaining double-bracket-wrapped words are
      # pointing to non-existing pages, so let's turn them into disabled
      # links by greying them out and changing the cursor
      current_note.content = current_note.content.gsub(
        /\[\[([^\]]+)\]\]/i, # match on the remaining double-bracket links
        <<~HTML.delete("\n") # replace with this HTML (\\1 is what was inside the brackets)
          <span title='There is no note that matches this link.' class='invalid-link'>
            <span class='invalid-link-brackets'>[[</span>
            \\1
            <span class='invalid-link-brackets'>]]</span></span>
        HTML
      )
    end

    # Identify note backlinks and add them to each note
    all_notes.each do |current_note|
      # Nodes: Jekyll
      notes_linking_to_current_note = all_notes.filter do |e|
        e.url != current_note.url &&
          (e.content.include?(current_note.url) || metadata_links[e].include?(current_note))
      end

      # Nodes: Graph
      graph_nodes << {
        id: note_id_from_note(current_note),
        path: "#{site.baseurl}#{current_note.url}#{link_extension}",
        label: current_note.data['title'],
        placeholder: current_note.data['placeholder'] || false,
      } unless current_note.path.include?('_notes/index.html')

      # Edges: Jekyll
      current_note.data['backlinks'] = notes_linking_to_current_note

      # Edges: Graph
      notes_linking_to_current_note.each do |n|
        graph_edges << {
          source: note_id_from_note(n),
          target: note_id_from_note(current_note),
        }
      end
    end

    File.write('_includes/notes_graph.json', JSON.dump({
      edges: graph_edges,
      nodes: graph_nodes,
    }))
  end

  def note_id_from_note(note)
    note.data['title'].bytes.join
  end
end
