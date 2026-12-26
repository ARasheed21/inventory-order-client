# Feature 007: Offline and release

Phase 6 and the last one of the customer app, as approved in
[Flutter customer app: design and phases](https://claude.ai/artifact/S7PUkrVRKTf4ggAjm5hFfG) on
25 December 2026. It fulfils the rules of the constitution on offline data (3, 4) and on security (8).

## What the customer can do

- Open the app without a connection and still see the products and orders this phone has loaded.
- See that this information is saved and may be out of date.
- Search the saved products and filter them by category.

Changing anything still needs a connection.

## Rules

### Saved products and orders

- Every product and order that the app loads is saved on the phone with Drift.
- The Shop and Orders tabs show what is saved at once and ask the server at the same time. The answer
  replaces it. When there is no answer, what is saved stays and is marked as possibly out of date.
- With nothing saved, the tabs explain the failure and offer to try again, as before.
- An answer from the server is never replaced by something saved.
- The order list loads itself again when the live connection is back. The shop does after a pull.
- The time left to pay is never taken from the phone. It stays unknown until the server answers.
- A product or order that the server no longer has is removed from the phone when it is opened.
- When the phone cannot save or read, the app works as without saved data, and the problem is reported.

### Privacy

- Saved data belongs to the login that loaded it. It is deleted when that login ends, whether by
  signing out or by expiring, and also when another one starts.
- Each row names its owner and is only shown to that owner, even if deleting it failed.
- An answer that arrives after signing out is not saved.
- Android does not copy the app's data into backups or to a new phone.

### Release build

- `app/tool/build_release.sh` makes the build, the same way on a computer and on GitHub. It stops with
  the name of whatever setting is missing or wrong.
- It is signed with the app's own key. Without that key there is no release build; the debug key is
  never used. Key and passwords stay out of git.
- It has internet access, is obfuscated, and keeps the symbols that make crash reports readable.
- Its version comes from the tag, and its version code grows with each run.
- A `v*` tag releases the mobile app only. The paused Jaspr dashboard is not deployed any more.

### Certificate pins

- A pin is the SHA-256 of the public key (SPKI) in the server's certificate, in hex. It stays the same
  when the certificate is renewed with the same key.
- The app checks it when the connection opens, before it sends anything, for REST and for live messages.
- The pin comes on top of the normal checks: a certificate that is not valid is refused, whatever its key.
- Only the servers of the API are pinned. Crash reports go to another server.
- A refused server looks like a missing connection to the customer, and is reported.
- Several pins may be given, so that the next key can be announced before the change.
- A staging build needs `https` and `wss` addresses.

## Not in this phase

Changing data while offline. The timeline, the cart and the profile offline. Real releases: they need a
backend with HTTPS, which does not exist yet, and the secrets in GitHub.

## Decisions

| Question | Choice | Reason |
|---|---|---|
| Show saved data at once or only after a failure? | At once | A bad connection takes 10 seconds to fail. The product page already works this way |
| Pin the certificate or its key? | The key | The certificate changes every few months, and each change would lock out every installed app |
| Where is the pin checked? | In Dart's `connectionFactory`, for every client | Dio's own check comes after the request, with its password, was sent. `badCertificateCallback` is only asked about certificates that are already invalid |
| Encrypt the database? | No | Android keeps it private to the app. It has no passwords or tokens; those stay in the secure storage |

## Contract

No change.
