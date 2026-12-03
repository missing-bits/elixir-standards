# Public account actions

Part of the `elixir-phoenix` skill. Cite rules in review findings as
`(standard: elixir-phoenix, rule: <id>)`.

- A password log-in limits failed attempts per account and per client.
  Unthrottled, anyone who reaches the port guesses passwords without
  limit, and each guess costs the server a full password hash.
(id: `phx-unthrottled-login`; severity: important; source: this standard)
- An action that needs no login and sends mail per request (a login
  link, a password reset) is throttled per recipient. Unthrottled,
  anyone floods a mailbox and spends the sender's quota and reputation.
(id: `phx-unthrottled-mail`; severity: important; source: this standard)
- Such an action answers the same whether or not the account exists,
  timing included: mail sent inside the request only for a known
  address tells which addresses have accounts.
(id: `phx-account-enumeration`; severity: important; source: this standard)
