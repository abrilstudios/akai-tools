# akai-tools: MIDI tools for the Akai S2800, the MPC2000XL and the EP-133

default:
    @just --list

# Install the package with the MIDI backend
setup:
    uv sync --extra hardware

# Device tests; every test needs its device connected (MARK: s2800 or ep133)
test MARK="s2800":
    uv run --with pytest pytest -m {{MARK}}

# S2800 SysEx protocol tool (spec lookup, device read/write)
s2800-agent *ARGS:
    uv run rcy-s2800-agent {{ARGS}}

# S2800 sample upload/list/delete over MIDI
s2800 *ARGS:
    uv run rcy-s2800 {{ARGS}}

# MPC2000XL sample upload via MIDI SDS (requires SHIFT+MIDI/SYNC > DUMP [F2] on the MPC)
mpc *ARGS:
    uv run rcy-mpc {{ARGS}}

# Start the ADK agent server (needs the agent extra and credentials in src/python/s2800/agent/.env)
agent-start PORT="8000":
    uv run adk api_server \
        --session_service_uri "sqlite:///.agent-sessions.db" \
        --auto_create_session --port {{PORT}} \
        src/python/s2800

# Stop the ADK agent server
agent-stop:
    pkill -f "adk api_server" && echo "Stopped." || echo "Not running."

# TR-909 style web controller for an S2800 program (standalone HTML, no server)
controller PROG="3" LOOK="default":
    open -a "Google Chrome" "file://{{justfile_directory()}}/tools/bin/909-controller.html?program={{PROG}}&look={{LOOK}}"
