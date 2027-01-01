// RUN: %target-run-simple-swift
// REQUIRES: executable_test

var configurationCalls = 0

func makeConfiguration() -> Int {
  configurationCalls += 1
  return configurationCalls
}

@propertyWrapper
struct Configured<Value> {
  var wrappedValue: Value
  let projectedValue: Int
}

extension Configured {
  init(wrappedValue: Value, configuration: () -> Int) {
    self.wrappedValue = wrappedValue
    self.projectedValue = configuration()
  }
}

struct Memberwise {
  @Configured(configuration: { makeConfiguration() }) var value: Int?
}

final class Explicit {
  @Configured(configuration: { makeConfiguration() }) var value: Int

  init(value: Int) {
    self.value = value
  }
}

precondition(configurationCalls == 0)
let memberwise = Memberwise(value: nil)
precondition(memberwise.value == nil && memberwise.$value == 1)

let explicit = Explicit(value: 5)
precondition(explicit.value == 5 && explicit.$value == 2)
explicit.value = 7
precondition(explicit.value == 7 && explicit.$value == 2)
precondition(configurationCalls == 2)
