# Attaching an image to an issue (Claude in Chrome)

Only result screenshots the user approved, never source or design assets. An upload to `user-attachments` cannot be deleted afterwards.

`gh` and the REST API cannot upload attachments; use the Claude in Chrome tools on the issue page. The comment box has no `<input type=file>` until clicked, and `file_upload` refuses the "add files" button, so:

1. `navigate` to the issue; `javascript_tool` injects `<input type=file id=tmp-upload>` into `document.body`; `find` returns its ref.
2. `file_upload` the local image path to that ref (the file must be one the user shared with the session).
3. `javascript_tool` builds a `DataTransfer` from `input.files[0]`, dispatches a bubbling `drop` `DragEvent` on the comment `<textarea>`, removes the temp input, waits about 4 s, then reads `textarea.value`: GitHub has written `<img ... src="https://github.com/user-attachments/assets/<id>">` there.
4. Do not submit the comment. Take the `user-attachments` URL and put it in the issue body (`gh issue edit --body-file`) with this block, so it does not render too big:
   `**Screenshot:**` then `<img src="<url>" width=30% height=30%>`.
5. Check the render with `gh api repos/{owner}/{repo}/issues/<n> -H "Accept: application/vnd.github.html+json" --jq .body_html` (a signed `private-user-images` src means it works); a plain `curl` of the URL returns 404 on a private repo.

Without a browser tool, leave the placeholder for the user.
