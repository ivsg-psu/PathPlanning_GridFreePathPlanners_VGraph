# README_IMAGES.md

IVSG template: README_IMAGES v1.2 (2026-12-16)

This folder keeps, for the long term, the images the repo's documentation uses: the README and the Markdown documents in `Documents/`. Nothing else goes here.

## What goes here, and what does not

- **Here:** an image the README or a document in `Documents/` links to, kept as long as that document uses it.
- **Not here:** scratch pictures, pictures made for a review or a chat, test output, photos and other large files.

## Names: after the image's use, never a work item

- **For a document:** `<DocTopic>_<what>.<ext>`, where `<DocTopic>` is the document's name without `Documentation_VGraph_`. Example: `Documents/Documentation_VGraph_DemoExplanation_buildGraph.md` uses `DemoExplanation_buildGraph_lastPanel.png`.
- **For the README:** named after the function it shows, for example `fcn_VGraph_plotVGraph.png`.
- **Never** a work-item number (W031, T002) in the name.

## Linking and size

Link an image by a relative path from the document, for example:

    ![The visibility graph](../Images/DemoExplanation_buildGraph_lastPanel.png)

Keep each image small (a PNG of a figure, or a short GIF) and commit it with the document. Every file must stay under the repo's 20 MB limit.
