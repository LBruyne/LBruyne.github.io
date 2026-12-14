# Academic CV

From the website repository root, run:

```sh
ruby CV/build.rb
```

The build requires Ruby and XeLaTeX (TeX Live or MacTeX). It compiles twice in a temporary directory and replaces `files/CV.pdf` when both passes succeed. Commit the updated PDF with the source changes to publish it.

Edit `Xuanming Liu.tex` for education, teaching, service and other experience. The publication list comes from the website's `_publications/*.md` files, including the author order, venue, CCF classification and available paper, preprint and code links.
