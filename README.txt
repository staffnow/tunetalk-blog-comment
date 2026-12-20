STAFF NOW — BLOG COMMENT RESEARCH WORKSPACE

PURPOSE
This version is focused only on Workflow B: Blog Comment Research & Outreach. The Facebook Group posting interface has been removed.

WORKFLOW
1. Claim a shared keyword using the existing Supabase keyword-claim system.
2. Generate 25 Google search footprints using the selected keyword.
3. Search Google and inspect relevant articles manually.
4. Check each article's relevance, publication date, comment availability, and site rules.
5. Enter the exact blog article URL and optional comment context.
6. Generate a comment prompt, copy it, and paste it into ChatGPT or Gemini.
7. Review the suggested comment and submit manually only when it adds value and follows the site's policies.

FILES
- index.html: Blog Comment Research Workspace application. The 337-keyword inventory remains embedded in this file and is also supplied as keywords.json.
- config.js: Existing browser-safe Supabase project configuration.
- keywords.json: Backup copy of the keyword inventory.
- opportunities.json: Preserved opportunity records.
- source-research.tsv: Preserved source research data.
- supabase_schema_seed.sql: Reference copy of the existing database schema and seed instructions.

DEPLOYMENT
Keep index.html and config.js in the same directory and deploy them together. The other data files are retained as project data and backups.

SUPABASE COMPATIBILITY
The app continues to use the existing Supabase project and existing RPC functions/table for shared keyword claims. The database inventory is not moved: the keyword list is embedded in index.html and passed to the existing RPC functions. Supabase stores claim records.

Do not truncate or delete existing claim records. No schema migration is required for this interface-only update. The supplied SQL is retained for reference; do not rerun it just because this interface was updated.

IMPORTANT LIMITS
- The app generates Google search queries and AI prompts; it does not scrape Google or verify comment availability automatically.
- Search results must be opened and assessed manually.
- ChatGPT/Gemini buttons open their websites; the prompt must be copied and pasted by the user.
- The app does not automatically submit blog comments, bypass moderation, or guarantee backlinks.
- Do not post irrelevant, repetitive, fabricated, or promotional comments. Add a link only when genuinely useful and permitted by the website.
