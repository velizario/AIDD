# Definition of Ready

An agent can only build what is written down. The proposal step checks this list and turns gaps into open questions, but fixing the ticket first is faster.

**All tickets**
- [ ] The outcome in one or two sentences: what is true when this is done
- [ ] Acceptance criteria that can be tested without asking anyone (Given / When / Then)
- [ ] The affected services or areas
- [ ] What is out of scope, where there is doubt
- [ ] An estimated [risk tier](risk-tiers.md)

**Bugs:** steps to reproduce or a link to the error; expected and actual behaviour; who is affected.

**Features:** why it is needed; contract changes; needs such as volume, speed, security and compatibility.

**Refactoring and optimisation:** what is wrong today and why now; the scope; confirmation that callers see no difference; for an optimisation, the target and how it is measured.

Example:

```
Given a signed-in user without access to account A
When they open the order list of account A
Then the response is 403
And no data of account A is returned
```
