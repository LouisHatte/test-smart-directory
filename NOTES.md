# Notes

## Notes: SmartDirectory.sol & SmartDirectoryLib.sol

```ts
// Space between SD and SDL version better?
"SD 1.09SDL 1.17";
```

```ts
// Why?, Dangerous?
self.registrants.push(address(0)); // list of addresses start at 1

// start at 1 is about using a trick:
// require(_registrantIndex > 0, "Index 0 is not used, list starts at 1");
// registrant.index = self.registrants.length;
// require(self.registrantData[_registrantAddress].index == 0, "registrant already known");
```

Is it better to make a lib and use it? Or is it better to make a virtual contract as a. base and inherit?

A SmartDirectory with `AdminCode = selfDeclaration` mode can still have Parents? Why?
Parents are still required to manage reference status and activationCode status.

Cannot go back to `ActivationCode = pending` mode, is it risky? Is `pending` mode useful in the end?
The goal is for Parents to setup their SmartDirectory first. If something goes wrong, they can close it.

```ts
// typo? "created" instead of "create"?
"in selfDeclaration mode, just create a reference, registrant will be create from msg.sender";
```

```ts
// can this happen? How?
require(registrantIndex <= self.registrants.length, "Index too large");
```

Cannot disable a registrant in `AdminCode = selfDeclaration` mode? Why?

```ts
// Storage could maybe be improved to avoid for loops and save gas
struct SmartDirectoryStorage {
    ISmartDirectoryLib.ActivationCode activationCode;
    ISmartDirectoryLib.AdminCode adminCode;
    address parent1;
    address parent2;
    string contractUri;
    address[] registrants;
    mapping(address => Registrant) registrantData;
    mapping(address => Reference) referenceData;
}
```

Disabling a registrant by setting its index to 0 can be a bad practice I think. It's confusing. Maybe this is a way to save gas...

Can have same registrant multiple times in the same list. Could be a problem and should not be handled by the frontend only. Hackers don't need a frontend to interact with the contract.

`for loops` can be gas consuming if the array gets too big. Merkle trees can be a great solution to this problem.

Parents must add themself in the registrant list to update references' status in parentsAuthorized mode. Is it fine?

Why `createReference()` returns a boolean but not `updateReferenceStatus()`?

Cannot retrieve all Reference status history all at once? Good or bad idea?

`activeRegistrant` modifier in `SmartDirectory.sol` is never used.

## V2 Proposal

- Split SmartDirectory into 2 different contracts: SmartDirectory (selfDeclaration mode), PrivateSmartDirectory (parentsAuthorized mode), could remove a lot of duplacted code and simplify logic
- Remove AdminCode logic
- Remove SmartDirectoryLib
- Use custom errors (best practice nowadays)
- Contract storage not in a struct anymore (except if there was some sort of proxy reason behind it)
- Add immutable variables
- Remove for loops somehow
- Find another way than setting a value to 0 to disable a registrant (except for gas reason)
