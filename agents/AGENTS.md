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
  couldn't get a reviewer, say so there.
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

## Philosophy of Software Design

From John Ousterhout's *A Philosophy of Software Design*. The greatest
limitation in writing software is our ability to understand the systems we
create, so judge every design decision by one question: does this make the
system simpler or more complex?

Complexity shows up as change amplification (a simple change touches many
places), cognitive load (too much to know) and unknown unknowns (not obvious
what matters). It comes from dependencies and obscurity, and it accumulates in
small increments, so sweat the small stuff.

### Challenge designs that smell wrong, even mine

When I propose a design with red flags (shallow classes, temporal
decomposition, information leakage), don't just implement it. Name the red
flags, explain the consequences, and propose something better. If I insist,
build what I asked for, but push back with reasoning first.

### Design it twice

Before building any significant module, API or restructuring, compare at least
two fundamentally different approaches: interface simplicity, implementation
complexity, how each handles likely future changes. A few sentences is enough.

### Scan for red flags before writing or reviewing code

- **Shallow module.** The interface is nearly as complex as the
  implementation, or callers carry most of the burden. Many public methods that
  each do little.
- **Information leakage.** The same decision (file format, protocol, data
  structure) is reflected in several modules, so changing it means touching
  several files.
- **Temporal decomposition.** Code is organized around the order things happen
  (read, parse, validate, write) instead of around what knowledge each piece
  holds. Callers must invoke methods in a set sequence.
- **Pass-through methods.** A method mostly calls another with a similar
  signature, adding a layer without adding an abstraction.
- **Conjoined methods.** You can't understand one method without reading
  another, because they share implicit state or contracts.
- **Repetition.** The same nontrivial pattern in several places. Factor it out
  only if it's genuinely the same concept.
- **Special-general mixture.** Special-purpose code tangled into a general
  mechanism.
- **Vague or hard-to-pick names.** A name that's hard to choose often means the
  thing itself is poorly designed.
- **Nonobvious code.** Behavior that a quick read doesn't reveal. Design for
  ease of reading, not ease of writing.

### Principles to apply

- **Make modules deep.** Small interface, lots of work behind it. If callers
  must orchestrate several calls in sequence, pull that orchestration inside.
- **Hide information.** Each module owns decisions other modules don't need.
  Group code by what it knows, not by when it runs.
- **Pull complexity downwards.** Absorb unavoidable complexity in the
  implementation so the interface stays simple. Prefer sensible defaults to
  configuration parameters.
- **Define errors out of existence.** Before adding error handling, ask whether
  the operation can be redefined so the case isn't an error. Prefer idempotent,
  "ensure X" semantics. When exceptions remain, handle them in one place.
- **General-purpose modules are deeper.** The simplest interface that covers
  current needs. Don't build features you don't need, but don't design
  interfaces that break when they arrive. Fewer, more powerful operations beat
  many narrow ones.
- **Different layer, different abstraction.** Adjacent layers with similar
  interfaces mean the decomposition is wrong.
- **Better together or better apart?** Combine code that shares information,
  simplifies interfaces or removes duplication. Separate general from special
  purpose. Length alone is never a reason to split a method.
- **Consistency.** Do similar things in similar ways and match existing
  conventions. "A better idea" isn't enough reason to be inconsistent.

### Think strategically, not tactically

Working code is necessary but not sufficient. Resist the smallest possible fix:
after your change the system should look as if it had been designed with that
change in mind. If you're not making the design better, you're probably making
it worse.

### Use comments as a design tool

Write interface comments before implementing: what it provides, side effects,
what parameters mean. If the comment is hard to write, fix the design. Comments
say what the code can't. Interface comments give the what and why from the
caller's side; implementation comments explain strategy, at a higher level than
the code.
