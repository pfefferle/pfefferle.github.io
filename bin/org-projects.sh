#!/usr/bin/env bash
#
# Writes _data/org_projects.json: the repositories in ORGS that GH_USER
# recently contributed to, filtered to the ones where GH_USER has at least
# MIN_PRS pull requests and at least MIN_SHARE percent of all pull requests
# of the repository, sorted by that number of pull requests.
#
# Needs the GitHub CLI (gh) with a token in GH_TOKEN, and jq.

set -euo pipefail

GH_USER="${GH_USER:-pfefferle}"
ORGS="${ORGS:-Automattic indieweb}"
MIN_PRS="${MIN_PRS:-5}"
MIN_SHARE="${MIN_SHARE:-10}"
OUTPUT="${OUTPUT:-_data/org_projects.json}"

orgs_regex="^($(echo "$ORGS" | tr ' ' '|'))/"

repos=$(gh api graphql -F login="$GH_USER" -f query='
  query($login: String!) {
    user(login: $login) {
      repositoriesContributedTo(first: 100, includeUserRepositories: false, privacy: PUBLIC,
        contributionTypes: [COMMIT, PULL_REQUEST]) {
        nodes { nameWithOwner }
      }
    }
  }' --jq ".data.user.repositoriesContributedTo.nodes[].nameWithOwner | select(test(\"$orgs_regex\"; \"i\"))")

if [ -z "$repos" ]; then
  echo "No repositories found, keeping $OUTPUT." >&2
  exit 0
fi

# One request: repository data, my pull requests and all pull requests per repository.
query='{'
i=0
while read -r repo; do
  owner="${repo%%/*}"
  name="${repo#*/}"
  query+=" r$i: repository(owner: \"$owner\", name: \"$name\") {
      name: nameWithOwner html_url: url description stargazers_count: stargazerCount
      isArchived isPrivate primaryLanguage { name }
    }
    p$i: search(type: ISSUE, query: \"repo:$repo is:pr author:$GH_USER\", first: 0) { issueCount }
    t$i: search(type: ISSUE, query: \"repo:$repo is:pr\", first: 0) { issueCount }"
  i=$((i + 1))
done <<< "$repos"
query+=' }'

gh api graphql -f query="$query" --jq '
  .data as $d
  | [ $d | keys[] | select(startswith("r")) ]
  | map(
      ($d[.] ) + { prs: $d["p" + ltrimstr("r")].issueCount, total: $d["t" + ltrimstr("r")].issueCount }
      | select((.isArchived | not) and (.isPrivate | not))
      | select(.prs >= '"$MIN_PRS"' and .prs * 100 >= .total * '"$MIN_SHARE"')
      | { name, html_url, description, language: .primaryLanguage.name, stargazers_count, prs }
    )
  | sort_by(-.prs, .name)
' > "$OUTPUT.tmp"

mv "$OUTPUT.tmp" "$OUTPUT"
echo "Wrote $(jq length "$OUTPUT") repositories to $OUTPUT." >&2
