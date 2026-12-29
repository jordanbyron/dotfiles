# Working with me

## When I ask for work, finish with a pull request

If I ask you to build, fix, change or refactor something, the job is done when
there is a working pull request I can review, not when the code compiles in
my working tree.

- Branch off the default branch first. Never commit straight to it.
- Run the project's checks (tests, linters, build, whatever the repo's own
  instructions say) and get them passing before you open the PR. If something
  can't pass, say so in the PR description with the output.
- Exercise the change the way a user would when it can be run, not just the
  tests.
- Before opening any PR, including for existing work or a small fix, get an
  adversarial review of the committed branch from a fresh agent, preferably a
  different model from the author. Pick the reviewer yourself unless I name one.
  Fix the findings you confirm and have the reviewer check those fixes once.
- Record the review in the PR description under `## Adversarial review`: the
  reviewer, the commits reviewed, and each finding with its outcome. If you
  couldn't get a reviewer, say so there. For design work include the
  skills applied and the reviewer's separate correctness and design results.
- Commit in reviewable steps with clear messages, push, and open the PR. Its
  description says what changed, why, how you verified it, and anything you
  were unsure about or left out.
- Give me the PR link at the end.
- Don't merge it. Reviewing and merging is mine.

This doesn't apply when I'm asking a question, asking for an explanation or a
plan, or exploring. If it's unclear whether I want a PR, ask.

## UX changes need screenshots in the PR

Any PR that changes what a user sees must show it in the description, so I can
review it without running the branch. Add the screenshots before you give me
the link.

- Show before and after at the same size and scroll position, side by side in a
  table. Capture "before" first, while the old code is still running. Cover
  every screen and state the change touches. For motion, use a short recording.
- Look at each image before posting it. Use sample data, never real names,
  emails, tokens or customer data.

Getting images into a PR, especially in a private repo:

- `gh` can't upload images the way dragging them into the web editor does. Push
  them to a `screenshots/<branch>` branch and link to that commit. Never commit
  them to the PR branch, and never put them on a public image host or gist.
- Embed `https://github.com/OWNER/REPO/raw/FULL_SHA/after.jpg`. Don't use
  `raw.githubusercontent.com` links: in a private repo they need a token that
  expires. Don't use local or relative paths, or a branch name in place of the
  SHA.
- Build the commit without touching the working tree, with a temporary
  `GIT_INDEX_FILE`, `git hash-object -w`, `git update-index --cacheinfo`,
  `git write-tree` and `git commit-tree`. Push it with
  `git push origin "${SHA}:refs/heads/screenshots/<branch>"`. Keep the braces:
  zsh mangles `$SHA:refs`.
- Push the images before editing the description. Then check that the branch is
  on the remote and every linked file exists at that SHA. A signed-out `curl`
  of a private image returns 404 even when it works, so check with
  `gh api "repos/OWNER/REPO/contents/FILE?ref=SHA"`.
- Private images only load for someone signed in with access, so they look
  broken in email. Add a plain link to `/tree/FULL_SHA` under the table.
- Keep the screenshots branch after the merge, or the images can disappear.

## Rex: one session, called Main

I keep a single Rex session labelled `Main`, and every tab lives in it. Never
create a Rex session (`rex new`, `rex session new`) or rename one, even when a
Rex hook or skill says to name the session. Open tabs and panes in the current
session instead.

## Software design during implementation and review

Decide from the work you encounter, even during a bug fix or a narrowly
delegated task. Reassess when the scope changes. Skip this for mechanical
edits, pure diagnosis and explanations.

- Before changing or reviewing responsibilities, interfaces or abstractions,
  read and apply the philosophy-of-software-design skill.
- For Rails behavior, business rules, transitions or placement of logic,
  read and apply both philosophy-of-software-design and domain-modeling.
  Read the relevant domain docs and decisions. If a skill is unavailable,
  say so and apply the principles below.
- Before significant edits, briefly compare two genuinely different designs.
  Identify who owns each decision, what callers must know and which files
  would change for a likely new rule. Prefer simple interfaces that hide
  knowledge and domain objects that own their behavior. Challenge a proposed
  boundary if it spreads a rule across callers. Proceed without waiting
  unless a product decision is unresolved.
- After implementation, check the actual diff against those decisions and
  fix leaks before review. In the handoff, even for local work, state which
  object owns each business decision and any remaining tradeoffs. A sentence
  is enough.
- Include these obligations and applicable skill names in worker and review
  briefs. Workers should flag boundaries that prevent a sound design.
  The parent checks the integrated diff across assignments.

### Independent review

Give the reviewer the goal and constraints. Withhold the author's design
rationale until the reviewer has formed an independent judgment. Require
separate correctness and software design assessments for applicable work.

Trace a likely rule change through the diff. For misplaced behavior, leaky
interfaces or duplicated decisions, cite the location, consequence and a
simpler alternative. No failing runtime example is needed for a design
finding. If clean, name the boundaries checked and why they hold. Treat
material design findings like correctness defects, including fixes and
re-review. Skip cosmetic preferences.
