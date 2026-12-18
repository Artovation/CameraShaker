local storage = game:GetService("ReplicatedStorage")
local TestEZ = require(storage.DevPackages.TestEZ)

type Results = { successCount: number, failureCount: number }
type Bootstrap = { run: (Bootstrap, { Instance }) -> Results }
local bootstrap = (TestEZ.TestBootstrap :: unknown) :: Bootstrap
local results = bootstrap:run({storage.Tests})
assert(results.failureCount == 0, "Playground tests failed")
assert(results.successCount > 0, "No passing tests found in ReplicatedStorage.Tests")
