# signature

Use this package when you hold an RSA private key and need an RS256 signature over some bytes, for example to sign a JSON Web Token such as a GitHub App assertion.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/signature", branch: "main")`
- `.product(name: "Signature", package: "signature")`
- `.product(name: "Signature Timestamped", package: "signature")`
- `.product(name: "Signature Test Support", package: "signature")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Signature` (library)
- `Signature Timestamped` (library)
- `Signature Test Support` (library)

## Traits

- `RSA`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Signature

- `Signature` (enum)
- `Signature.PS256` (enum)
- `Signature.PS256.Error` (enum)
- `Signature.RS256` (enum)
- `Signature.RS256.Error` (enum)
- `Signature.RSA` (enum)
- `Signature.RSA.Key` (struct)
- `Signature.RSA.Key.Error` (enum)

### Signature_Test_Support

- `Signature.RSA.Invented` (struct)

### Signature_Timestamped

- `Signature.Timestamped` (struct)
