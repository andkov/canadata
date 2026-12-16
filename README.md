# CanaData

CanaData is a project for exploring Canadian data with R and Quarto.
The [mission](ai/project/mission.md) and [method](ai/project/method.md)
describe how to start an analysis. No Canadian dataset has been selected yet.

This project starts from `rg-fides/quick-start-template-light` at commit
`5625c81cd1e220d366c1c0ee1048f06c9db02645`. The workflows and examples
below come from that template, not from analyses of Canada.

> [No one beginning a data science project should start from a blinking cursor.](https://towardsdatascience.com/better-collaborative-data-science-d2006b9c0d39) <br/>...Templatization is a best practice for things like using common directory structure across projects...<br/> -[Megan Risdal](https://towardsdatascience.com/@meganrisdal) Kaggle Product Lead.

This template provides a comprehensive foundation for **AI-augmented reproducible research projects**. It combines the best practices of reproducible research with  AI support infrastructure, which levereges generative LLMs and agent customization to construct and manage analytic pipelines. 

Refer to [RAnalysisSkeleton](https://github.com/wibeasley/RAnalysisSkeleton) for a deeper dive into reproducible research best practices.

## 🎭 AI Persona System

This project template includes 9 specialized AI personas, each optimized for different research tasks:

### **Core Personas**
- **🔧 Developer** - Technical infrastructure and reproducible code
- **📊 Project Manager** - Strategic oversight and coordination
- **🔬 Research Scientist** - Statistical analysis and methodology

### **Specialized Personas**  
- **💡 Prompt Engineer** - AI optimization and prompt design
- **⚡ Data Engineer** - Data pipelines and quality assurance
- **📈 Grapher** - Data visualization and display of informatioin
- **📝 Reporter** - Analysis communication and storytelling
- **🚀 DevOps Engineer** - Deployment and operational excellence
- **🎨 Frontend Architect** - User interfaces and visualization

You can switch between personas in VSCode:
- `Ctrl+Shift+P` → "Tasks: Run Task" → "Activate [Persona Name] Persona"  
- Instruct the chat agent to switch to the specific persona you name  

You can define persona's default context in `get_persona_configs()` function of `ai/scripts/dynamic-context-builder.R`:

```r
"project-manager" = list(
  file = "./ai/personas/project-manager.md",
  default_context = c("project/mission", "project/method", "project/glossary")
)
```

You can define what context files get a shortcut alias, so they can be integrated into the chat calls easily. See `get_file_map()` function in `ai/scripts/dynamic-context-builder.R`.



## 🧠 Memory System

The template includes an intelligent memory system that maintains project continuity:

- **`ai/memory/memory-human.md`** - Your decisions and reasoning, only humans can edit
- **`ai/memory/memory-ai.md`** - AI-maintained technical status, only AI can edit
- **`ai/memory/log/YYYY-MM-DD.md** - dedicated folder in which one file = one log entry. Helps to isolate large changes to a single file for easier tracking.

## 🚀 Quick Start Guide

### Step 1: Standard Setup

1. **Install Prerequisites**
   - [R (4.0+)](https://cran.r-project.org/)
   - [RStudio](https://rstudio.com/products/rstudio/) or [VS Code](https://code.visualstudio.com/)
   - [Git](https://git-scm.com/)
   - [Quarto](https://quarto.org/) (for reports)

2. **Open Project**
   - Open `canadata-dev.Rproj` in RStudio or `canadata-dev.code-workspace` in VS Code.
   - Run setup commands from the project root.

3. **Install R Dependencies** 
   
   **Choose your preferred approach:**

   **Option A: Enhanced CSV System (Default - Flexible)**
   ```r
   # Enhanced system with version constraints
   Rscript utility/enhanced-install-packages.R
   
   # Or original system (backward compatible)
   Rscript utility/install-packages.R
   ```
   
   **Option B: renv (Strict Reproducibility)**
   ```r
   # For exact reproducibility (research publication)
   Rscript utility/init-renv.R
   ```
   
   **Option C: Conda (Cross-Language Projects)**
   ```bash
   # For R + Python workflows
   conda env create -f environment.yml
   conda activate canadata-dev
   ```

### Step 2: AI Support System Setup

4. **Initialize AI System**
   - **In VS Code**: `Ctrl+Shift+P` → "Tasks: Run Task" → "Show AI Context Status"

5. **Use Core Instructions by Default**
   - A fresh checkout has no active persona. After using a specialized persona, choose
     **Activate Default Persona** in VS Code to return to core instructions and clear added context.

6. **Choose the first research question**

   Identify a measure, geography and time period. Record source-specific
   terms in [the glossary](ai/project/glossary.md) and update `config.yml`
   if the analysis needs additional data paths.

### Optional: Discover Canadian Public Data With MapleStats

If your organization permits the hosted service, start the `maplestats`
server from `.vscode/mcp.json` in VS Code. Reload the client if needed and
confirm `search_tools`, `plan_query`, and `call_tool` are available in chat.
For local stdio or other clients, see the
[MapleStats connection guide](https://maplestats.danielstats.io/connect.html).
No changes to the project's R or Conda environment are needed.

Use the [MapleStats discovery skill](.github/skills/maplestats/SKILL.md)
for project-specific guidance on the [upstream skill](https://github.com/dsanchezp18/maplestats-mcp/blob/main/skills/maplestats/SKILL.md).
Send only public search terms and identifiers. For a read-only pilot, ask:

> Find comparable monthly, seasonally adjusted Statistics Canada unemployment
> rates for Alberta and Canada for calendar year 2025. Report the table and
> vector IDs, population, units, frequency, reference periods, release date,
> and any quality or revision caveats. Do not edit files or run downloads.

Spot-check a returned value against the publisher. An MCP answer is not a
pipeline input: route approved sources through Ferry, Ellis, and validation
before using them in reports.
