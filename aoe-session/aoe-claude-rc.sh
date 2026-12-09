#!/usr/bin/env bash
# Launch Claude Code with Remote Control on, named after the aoe session it runs in.
#
# aoe runs this as the custom agent `claude-rc` (see setup-profiles.sh), so sessions
# are created with `aoe add ... --cmd claude-rc` and no --extra-args.
#
# Why a wrapper rather than `--extra-args "--remote-control <title>"`: aoe refuses to
# track or pin the conversation of a session whose extra args contain a flag it does
# not recognise ("argument --remote-control is not supported for a managed claude
# conversation"), so such a session comes back as a fresh conversation whenever aoe
# restarts it. A custom agent that the profile declares as executing `claude`
# (session.agent_execution_as / session.agent_config_dir) is accepted: aoe appends
# its own resume arguments, which arrive here in "$@" and pass through untouched.
#
# The Remote Control name is the aoe session's title, looked up from AOE_INSTANCE_ID
# (set by aoe in every session). Outside aoe, or if the lookup fails, Remote Control
# is still turned on, under Claude's default name.
set -uo pipefail

name=""
if [ -n "${AOE_INSTANCE_ID:-}" ]; then
  name="$(aoe session show "$AOE_INSTANCE_ID" ${AGENT_OF_EMPIRES_PROFILE:+-p "$AGENT_OF_EMPIRES_PROFILE"} 2>/dev/null \
    | sed -n 's/^Session: //p' | head -1)"
fi

if [ -n "$name" ]; then
  exec claude --remote-control "$name" "$@"
else
  exec claude --remote-control "$@"
fi
