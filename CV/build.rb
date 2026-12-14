#!/usr/bin/env ruby
require "date"
require "tmpdir"
require "yaml"

# Escape publication metadata before inserting it into LaTeX text or link arguments.
def tex(text)
  escapes = {
    "\\" => "\\textbackslash{}", "{" => "\\{", "}" => "\\}", "$" => "\\$",
    "&" => "\\&", "#" => "\\#", "%" => "\\%", "_" => "\\_",
    "~" => "\\textasciitilde{}", "^" => "\\textasciicircum{}", "π" => "$\\pi$"
  }
  text.gsub(Regexp.union(escapes.keys), escapes)
end

def publication_tex(paper)
  authors = tex(paper.fetch("excerpt").strip.sub(/\.\z/, ""))
  authors = authors.gsub(/\*\*(.+?)\*\*/) { "\\textbf{#{$1}}" }
  links = { "paper_url" => "Paper", "preprint_url" => "Preprint", "code_url" => "Code" }.map do |field, label|
    "\\href{#{tex(paper[field])}}{[#{label}]}" if paper[field]
  end.compact
  classification = [paper.fetch("ccf_rank"), paper["status"]].compact.join(", ")
  <<~TEX
    \\noindent\\begin{minipage}{\\linewidth}
    \\pubitem{#{tex(paper.fetch("title"))}}{#{links.join(" ")}}{#{authors}}{\\textit{#{tex(paper.fetch("venue"))}} (#{tex(classification)}).}
    \\end{minipage}\\par
  TEX
end

Dir.chdir(__dir__)
papers = Dir["../_publications/*.md"].sort.map do |path|
  front_matter = File.read(path, encoding: "UTF-8").split(/^---\s*$/, 3).fetch(1)
  YAML.safe_load(front_matter, permitted_classes: [Date])
end
# Match the site's reverse chronological order, including its order for equal dates.
papers = papers.each_with_index.sort_by { |paper, index| [paper.fetch("date"), index] }.reverse.map(&:first)

output = File.expand_path("../files/CV.pdf")
Dir.mktmpdir(".cv-", File.dirname(output)) do |temp|
  File.write(File.join(temp, "publications.tex"), papers.map { |paper| publication_tex(paper) }.join("\n"))
  2.times do
    success = system({ "TEXINPUTS" => "#{temp}:#{ENV['TEXINPUTS']}:" }, "xelatex",
                     "-no-shell-escape", "-interaction=nonstopmode", "-halt-on-error",
                     "-file-line-error", "-jobname=CV", "-output-directory=#{temp}", "Xuanming Liu.tex")
    abort "XeLaTeX failed to build the CV." unless success
  end
  File.rename(File.join(temp, "CV.pdf"), output)
end
puts "Updated #{output}"
