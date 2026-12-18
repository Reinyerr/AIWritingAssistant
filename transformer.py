import requests

# Transform text to Medieval Version
def transform_text(text, instruction):
    response = requests.post(
        "http://127.0.0.1:11434/api/generate",
        json={
            "model": "qwen2.5:3b",
            "prompt":(
                f"{instruction}\n"
                "Only return the rewritten text.\n"
                f"Text: {text}"
            ),
            "stream": False
        },
        timeout=60
    )

    #Checks for any errors and stops at Python if recieved
    response.raise_for_status()
    return response.json()["response"].strip()