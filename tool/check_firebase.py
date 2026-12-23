"""Integration check for Firebase Local Emulator Suite only."""
import json
import secrets
from urllib.request import Request, urlopen
from urllib.error import HTTPError

AUTH = "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:"
DB = "http://127.0.0.1:8080/v1/projects/demo-freight/databases/(default)/documents/users/"


def request(method, url, data=None, token=None, expected=200):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    body = json.dumps(data).encode() if data is not None else None
    try:
        with urlopen(Request(url, body, headers, method=method), timeout=20) as res:
            status, result = res.status, json.load(res)
    except HTTPError as e:
        status, result = e.code, json.loads(e.read())
    if status != expected:
        raise RuntimeError(f"{method} returned {status}, expected {expected}")
    return result


def account(action, email, password):
    return request("POST", AUTH + action + "?key=demo-key", {
        "email": email, "password": password, "returnSecureToken": True
    })


password = secrets.token_urlsafe(18)
email = secrets.token_hex(5) + "@example.test"
owner = account("signUp", email, password)
other = account("signUp", "second-" + email, secrets.token_urlsafe(18))
session = account("signInWithPassword", email, password)
assert owner["localId"] == session["localId"]
print("PASS: registration and login")
token = session["idToken"]
folder = DB + owner["localId"] + "/favorites"
url = folder + "/2"
doc = {"fields": {"id": {"integerValue": "2"}}}
request("PATCH", url, doc, token)
assert request("GET", url, token=token)["fields"] == doc["fields"]
assert len(request("GET", folder, token=token)["documents"]) == 1
print("PASS: write, read and list")
request("GET", url, expected=403)
request("GET", url, token=other["idToken"], expected=403)
request("DELETE", url, token=other["idToken"], expected=403)
request("PATCH", folder + "/3", doc, token, expected=403)
request("PATCH", folder + "/9", {"fields": {"id": {"integerValue": "9"}}}, token, expected=403)
print("PASS: anonymous, wrong owner and invalid ID denied")
request("DELETE", url, token=token)
assert not request("GET", folder, token=token).get("documents")
print("PASS: delete and empty list")
