---
bundle:
  name: knowledge-designer
  display_name: SST Knowledge Designer
  version: 0.2.0
  description: Curate domain evidence and build reviewed Semantic Spacetime models.

includes:
  - bundle: git+https://github.com/microsoft/amplifier-foundation@main
  - bundle: knowledge-designer:behaviors/knowledge-designer
---

@foundation:context/shared/common-system-base.md
@knowledge-designer:context/knowledge-designer-instructions.md
