from difflib import get_close_matches

def parse_command(user_input):
    #Strip whitespace
    user_input = user_input.strip()

    #No / then return None for both values
    if not user_input.startswith("/"):
        return None, None

    #Only split once so the /<command>, <text> are seperate
    parts = user_input.split(maxsplit=1)

    if len(parts) < 2:
        return None, None

    #Grabs the <command> only without the / & text
    command = parts[0][1:].lower()
    text = parts[1]

    return command, text

def resolve_command(command, commands):
    if command is None:
        return None

    #Exact match
    if command in commands:
        return command

    #Prefix Match
    matches = [
        name for name in commands
        if name.startswith(command)
    ]

    if len(matches) == 1:
        return matches[0]

    if len(matches) > 1:
        return None

    #Fuzzy Match
    matches=get_close_matches(
        command, commands, n=1, cutoff=0.75
    )

    if matches:
        return matches[0]

    return None