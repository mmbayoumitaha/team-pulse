"""Exercise the new rules in the Firestore emulator with real requests."""
import json, subprocess, sys, urllib.request, urllib.error

DOCS = "http://127.0.0.1:8099/v1/projects/demo-teampulse/databases/(default)/documents"
COMMIT = DOCS + ":commit"
NAME = "projects/demo-teampulse/databases/(default)/documents"
results = []


def token(email):
    return subprocess.check_output([sys.executable, "/tmp/jwt.py", email]).decode().strip()


def call(url, method, body, who):
    auth = "Bearer owner" if who == "owner" else "Bearer " + token(who)
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(url, data=data, method=method,
                               headers={"Authorization": auth, "Content-Type": "application/json"})
    try:
        urllib.request.urlopen(r)
        return 200
    except urllib.error.HTTPError as e:
        return e.code


def patch(path, fields, who, mask=None):
    url = DOCS + path
    if mask:
        url += "?" + "&".join("updateMask.fieldPaths=" + f for f in mask)
    return call(url, "PATCH", {"fields": fields}, who)


def create(path, fields, who):
    """Create a document the way the app does: with a server timestamp."""
    body = {"writes": [{
        "update": {"name": NAME + path, "fields": fields},
        "currentDocument": {"exists": False},
        "updateTransforms": [{"fieldPath": "createdAt", "setToServerValue": "REQUEST_TIME"}],
    }]}
    return call(COMMIT, "POST", body, who)


def review(who, report, status="approved"):
    """Review a report, with the server's time in reviewedAt."""
    body = {"writes": [{
        "update": {
            "name": NAME + "/reports/" + report,
            "fields": {"status": {"stringValue": status},
                       "reviewedBy": {"stringValue": who}},
        },
        "updateMask": {"fieldPaths": ["status", "reviewedBy", "reviewedAt"]},
        "updateTransforms": [{"fieldPath": "reviewedAt", "setToServerValue": "REQUEST_TIME"}],
    }]}
    return call(COMMIT, "POST", body, who)


def check(name, expected, actual):
    ok = expected == actual
    results.append((ok, name, expected, actual))
    print(("PASS " if ok else "FAIL ") + name + f"  (wanted {expected}, got {actual})")


def seed():
    people = {
        "leader@teampulse.app": ("leader", "software"),
        "leader2@teampulse.app": ("leader", "software"),
        "sublead@teampulse.app": ("subLead", "software"),
        "sublead2@teampulse.app": ("subLead", "software"),
        "member@teampulse.app": ("member", "software"),
        "other@teampulse.app": ("member", "software"),
    }
    for email, (role, team) in people.items():
        patch(f"/users/{email}", {
            "name": {"stringValue": email.split('@')[0]},
            "role": {"stringValue": role},
            "subTeam": {"stringValue": team},
        }, "owner")
    patch("/settings/app_config", {"allowChannelLeadReview": {"booleanValue": False}}, "owner")
    patch("/channels/ch-sw", {
        "name": {"stringValue": "Software"}, "parentId": {"nullValue": None},
        "path": {"arrayValue": {"values": [{"stringValue": "ch-sw"}]}},
        "subTeam": {"stringValue": "software"},
        "leadUserId": {"stringValue": "sublead@teampulse.app"}}, "owner")
    patch("/channels/ch-hw", {
        "name": {"stringValue": "Hardware"}, "parentId": {"nullValue": None},
        "path": {"arrayValue": {"values": [{"stringValue": "ch-hw"}]}},
        "subTeam": {"stringValue": "hardware"},
        "leadUserId": {"nullValue": None}}, "owner")

    def task(path, created, assigned, channel, status="pendingReview"):
        patch(path, {
            "title": {"stringValue": "t"}, "description": {"stringValue": ""},
            "type": {"stringValue": "side"}, "status": {"stringValue": status},
            "assignedTo": {"stringValue": assigned}, "createdBy": {"stringValue": created},
            "channelPath": {"arrayValue": {"values": [{"stringValue": channel}]}},
            "milestone": {"stringValue": ""},
            "dueDate": {"timestampValue": "2027-01-01T00:00:00Z"},
            "createdAt": {"timestampValue": "2026-12-29T00:00:00Z"},
            "hasBlocker": {"booleanValue": False}}, "owner")

    task("/tasks/t-member", "leader@teampulse.app", "member@teampulse.app", "ch-sw")
    task("/tasks/t-sublead", "leader@teampulse.app", "sublead@teampulse.app", "ch-sw")
    task("/tasks/t-self-leader", "leader@teampulse.app", "leader@teampulse.app", "ch-sw")
    task("/tasks/t-self-leader2", "leader2@teampulse.app", "leader2@teampulse.app", "ch-sw")
    # a task that is still open, for the edit checks
    task("/tasks/t-open", "leader@teampulse.app", "other@teampulse.app", "ch-sw", status="todo")
    task("/tasks/t-open-hw", "leader@teampulse.app", "other@teampulse.app", "ch-hw", status="todo")

    def report(path, author, task_id):
        patch(path, {
            "userId": {"stringValue": author}, "taskId": {"stringValue": task_id},
            "status": {"stringValue": "pendingReview"},
            "channelPath": {"arrayValue": {"values": [{"stringValue": "ch-sw"}]}},
            "createdAt": {"timestampValue": "2026-12-29T00:00:00Z"}}, "owner")

    report("/reports/r-member", "member@teampulse.app", "t-member")
    report("/reports/r-sublead", "sublead@teampulse.app", "t-sublead")
    report("/reports/r-self-leader", "leader@teampulse.app", "t-self-leader")
    report("/reports/r-self-leader2", "leader2@teampulse.app", "t-self-leader2")
    # A second submission on the same self-set task, so the sub-lead case is
    # reviewed on a report that is still waiting.
    report("/reports/r-self-leader-b", "leader@teampulse.app", "t-self-leader")


def main():
    seed()
    print("\n-- approval: the assigner approves --")
    check("member's task: the assigner approves", 200, review("leader@teampulse.app", "r-member"))
    check("member's task: a bystander member cannot", 403, review("other@teampulse.app", "r-member"))
    check("member's task: the author cannot", 403, review("member@teampulse.app", "r-member"))
    check("sub-lead's task: the assigner approves", 200, review("leader@teampulse.app", "r-sublead"))
    check("sub-lead's task: the author cannot", 403, review("sublead@teampulse.app", "r-sublead"))
    print("\n-- approval: a task you set for yourself --")
    check("another leader approves it", 200, review("leader2@teampulse.app", "r-self-leader"))
    check("a sub-lead approves it", 200, review("sublead2@teampulse.app", "r-self-leader-b"))
    check("the author cannot approve it", 403, review("leader@teampulse.app", "r-self-leader"))
    check("a second leader's own task: the other leader approves", 200,
          review("leader@teampulse.app", "r-self-leader2"))

    print("\n-- scopes --")
    check("a leader edits a task anywhere", 200,
          patch("/tasks/t-open-hw", {"title": {"stringValue": "x"}}, "leader@teampulse.app", mask=["title"]))
    check("a sub-lead edits a task in their own channel", 200,
          patch("/tasks/t-open", {"title": {"stringValue": "z"}}, "sublead@teampulse.app", mask=["title"]))
    check("a sub-lead cannot edit outside their channel", 403,
          patch("/tasks/t-open-hw", {"title": {"stringValue": "w"}}, "sublead@teampulse.app", mask=["title"]))
    check("a member cannot edit someone else's task", 403,
          patch("/tasks/t-open", {"title": {"stringValue": "v"}}, "other@teampulse.app", mask=["title"]))
    check("a sub-lead cannot delete a task", 403, call(DOCS + "/tasks/t-open", "DELETE", {}, "sublead@teampulse.app"))
    check("a leader deletes someone else's task", 200,
          call(DOCS + "/tasks/t-open", "DELETE", {}, "leader@teampulse.app"))
    check("a leader cannot delete a task assigned to himself", 403,
          call(DOCS + "/tasks/t-self-leader", "DELETE", {}, "leader@teampulse.app"))
    check("a sub-lead cannot delete a task either way", 403,
          call(DOCS + "/tasks/t-sublead", "DELETE", {}, "sublead@teampulse.app"))
    check("nobody edits a submitted task", 403,
          patch("/tasks/t-member", {"title": {"stringValue": "frozen"}}, "leader@teampulse.app", mask=["title"]))

    print("\n-- permissions are not self-service --")
    grant = {"permissions": {"mapValue": {"fields": {"task.edit": {"stringValue": "team"}}}}}
    check("a leader grants permissions to someone else", 200,
          patch("/users/member@teampulse.app", grant, "leader@teampulse.app", mask=["permissions"]))
    check("a sub-lead cannot grant permissions", 403,
          patch("/users/member@teampulse.app", grant, "sublead@teampulse.app", mask=["permissions"]))
    check("nobody changes their own permissions", 403,
          patch("/users/leader@teampulse.app", grant, "leader@teampulse.app", mask=["permissions"]))
    check("nobody changes a role", 403,
          patch("/users/member@teampulse.app", {"role": {"stringValue": "leader"}},
                "leader@teampulse.app", mask=["role"]))
    check("a leader adds a member", 200,
          patch("/users/new@teampulse.app", {"name": {"stringValue": "n"},
                                             "role": {"stringValue": "member"},
                                             "subTeam": {"stringValue": "software"}}, "leader@teampulse.app"))
    check("a member cannot add a member", 403,
          patch("/users/new2@teampulse.app", {"name": {"stringValue": "n"},
                                              "role": {"stringValue": "member"},
                                              "subTeam": {"stringValue": "software"}}, "member@teampulse.app"))

    print("\n-- the member's own settings (the .has() bug) --")
    check("a member saves their own notification preferences", 200,
          patch("/users/member@teampulse.app",
                {"notificationPrefs": {"mapValue": {"fields": {
                    "blocker": {"mapValue": {"fields": {"push": {"booleanValue": False}}}}}}}},
                "member@teampulse.app", mask=["notificationPrefs"]))
    check("a member cannot clear their own mustChangePin", 403,
          patch("/users/member@teampulse.app", {"mustChangePin": {"booleanValue": False}},
                "member@teampulse.app", mask=["mustChangePin"]))
    check("a member cannot edit someone else's preferences", 403,
          patch("/users/other@teampulse.app",
                {"notificationPrefs": {"mapValue": {"fields": {}}}},
                "member@teampulse.app", mask=["notificationPrefs"]))

    print("\n-- task create --")
    base = {
        "title": {"stringValue": "new"}, "description": {"stringValue": ""},
        "type": {"stringValue": "side"}, "status": {"stringValue": "todo"},
        "assignedTo": {"stringValue": "member@teampulse.app"},
        "createdBy": {"stringValue": "member@teampulse.app"},
        "channelPath": {"arrayValue": {"values": [{"stringValue": "ch-sw"}]}},
        "milestone": {"stringValue": ""},
        "dueDate": {"timestampValue": "2027-01-01T00:00:00Z"},
        "hasBlocker": {"booleanValue": False},
    }
    check("a member creates their own side task", 200, create("/tasks/new-task", base, "member@teampulse.app"))
    check("a task cannot be created approved", 403,
          create("/tasks/bad-1", {**base, "status": {"stringValue": "approved"}}, "member@teampulse.app"))
    check("a member cannot create work for someone else", 403,
          create("/tasks/bad-2", {**base, "assignedTo": {"stringValue": "other@teampulse.app"}},
                 "member@teampulse.app"))
    check("a leader hands out work", 200,
          create("/tasks/ok-2", {**base, "createdBy": {"stringValue": "leader@teampulse.app"}},
                 "leader@teampulse.app"))

    print("\n-- channels --")
    def channel(name, path, parent=None, lead=None):
        return {"name": {"stringValue": name},
                "parentId": {"nullValue": None} if parent is None else {"stringValue": parent},
                "path": {"arrayValue": {"values": [{"stringValue": p} for p in path]}},
                "subTeam": {"stringValue": "software"},
                "leadUserId": {"nullValue": None} if lead is None else {"stringValue": lead}}
    check("a sub-lead adds a branch under their own channel", 200,
          create("/channels/branch-1", channel("Branch", ["ch-sw", "branch-1"], "ch-sw"),
                 "sublead@teampulse.app"))
    check("a sub-lead cannot name a lead", 403,
          create("/channels/branch-2", channel("Branch", ["ch-sw", "branch-2"], "ch-sw",
                                               lead="sublead@teampulse.app"), "sublead@teampulse.app"))
    check("a member cannot create a channel", 403,
          create("/channels/branch-3", channel("Branch", ["branch-3"]), "member@teampulse.app"))
    check("a leader creates a channel with a lead", 200,
          create("/channels/lead-ch", channel("Lead", ["lead-ch"], lead="leader@teampulse.app"),
                 "leader@teampulse.app"))

    print("\n-- alerts --")
    alert = {"type": {"stringValue": "blocker"}, "taskId": {"stringValue": "t-member"},
             "audience": {"stringValue": "channelTreeAndLeader"},
             "channelPath": {"arrayValue": {"values": [{"stringValue": "ch-sw"}]}},
             "message": {"stringValue": "m"},
             "createdAt": {"timestampValue": "2026-12-29T00:00:00Z"}}
    patch("/alerts/a-member", alert, "owner")
    check("the member clears their own blocker alert", 200,
          call(DOCS + "/alerts/a-member", "DELETE", {}, "member@teampulse.app"))
    patch("/alerts/a-member2", alert, "owner")
    check("somebody else cannot delete that alert", 403,
          call(DOCS + "/alerts/a-member2", "DELETE", {}, "other@teampulse.app"))

    failed = [r for r in results if not r[0]]
    print(f"\n{len(results) - len(failed)}/{len(results)} checks passed")
    for _, name, want, got in failed:
        print("  FAILED:", name, "wanted", want, "got", got)


main()
