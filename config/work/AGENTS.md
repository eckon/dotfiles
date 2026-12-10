# Agents (work specific)

## C# / dotnet

- never run tests yourself, always ask the user to run them and provide the test result
  - reason: test setup is complex and needs special setup
  - allow: when user is requesting the agent to run it explicitly

## generated and deterministic setups

- when we have a setup that has a deterministic way, then always use the needed tools instead of manually creating/adding them
  - for examples, migrations, schemas, snapshots, etc. all should be done via a tool not the AI itself
  - reason: tools handle all cases already and can be trusted without further validation
  - allow: when further changes are needed and user gave permission after requesting it
