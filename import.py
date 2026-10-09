import argparse
import csv
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

FIREFLY_URL = "https://gateway.example-tailnet.ts.net:8081"

SOURCE_TO_ACCOUNT = {
    "0000": "my debit card",
    "1111": "my debit card",
    "mybank": "my debit card",
}

PLACEHOLDER_TAG = "удалить-перед-импортом"

CASH_COUNTERPARTY = {
    "снятие наличных": "Наличные (без детализации)",
    "внесение наличных": "Внесение наличных",
}


def api(method, path, token, body=None):
    req = urllib.request.Request(
        FIREFLY_URL + path,
        method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={
            "Authorization": f"Bearer {token}",
            "Accept": "application/vnd.api+json",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, json.loads(resp.read() or b"{}")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"{}")


def find_asset_accounts(token):
    accounts, page = {}, 1
    while True:
        status, data = api("GET", f"/api/v1/accounts?type=asset&page={page}", token)
        if status != 200:
            sys.exit(f"Не удалось получить счета: HTTP {status} {data}")
        for acc in data["data"]:
            accounts[acc["attributes"]["name"]] = acc["id"]
        pagination = data["meta"]["pagination"]
        if pagination["current_page"] >= pagination["total_pages"]:
            return accounts
        page += 1


def find_placeholders(token, until):
    tag = urllib.parse.quote(PLACEHOLDER_TAG)
    found, page = [], 1
    while True:
        status, data = api("GET", f"/api/v1/tags/{tag}/transactions?page={page}", token)
        if status == 404:
            return found
        if status != 200:
            sys.exit(f"Не удалось получить метку «{PLACEHOLDER_TAG}»: HTTP {status} {data}")
        for group in data["data"]:
            split = group["attributes"]["transactions"][0]
            if split["date"][:10] <= until:
                found.append((group["id"], split["date"][:10], split["description"], split["amount"]))
        pagination = data["meta"]["pagination"]
        if pagination["current_page"] >= pagination["total_pages"]:
            return found
        page += 1


def remove_placeholders(token, until, dry_run):
    placeholders = find_placeholders(token, until)
    for group_id, date, description, amount in placeholders:
        if dry_run:
            print(f"будет удалена временная запись: {date} {description} {float(amount):.2f}")
            continue
        status, data = api("DELETE", f"/api/v1/transactions/{group_id}", token)
        if status == 204:
            print(f"удалена временная запись: {date} {description} {float(amount):.2f}")
        else:
            sys.exit(f"Не удалось удалить временную запись {description}: HTTP {status} {data}")
    return len(placeholders)


def normalize(row):
    if "kind" in row:
        return {
            "source": "leumi",
            "counterparty": CASH_COUNTERPARTY.get(row["kind"], row["description"]),
            "notes": f"Leumi · {row['kind']} · אסמכתא {row['reference']}",
            "tag": "import-leumi",
            **row,
        }
    return {
        "source": row["card"],
        "counterparty": row["description"],
        "notes": f"Карта {row['card']} · категория Max: {row['max_category']}",
        "tag": "import-max",
        **row,
    }


def build_transaction(row, account_id):
    amount = float(row["amount"])
    incoming = amount > 0
    split = {
        "type": "deposit" if incoming else "withdrawal",
        "date": row["date"],
        "amount": f"{abs(amount):.2f}",
        "currency_code": row["currency"],
        "description": row["description"],
        "notes": row["notes"],
        "tags": [row["tag"]],
    }
    if incoming:
        split["source_name"] = row["counterparty"]
        split["destination_id"] = account_id
    else:
        split["source_id"] = account_id
        split["destination_name"] = row["counterparty"]
    if row.get("foreign_currency"):
        split["foreign_amount"] = f"{abs(float(row['foreign_amount'])):.2f}"
        split["foreign_currency_code"] = row["foreign_currency"]
    return {"error_if_duplicate_hash": True, "apply_rules": True, "transactions": [split]}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("csv_file")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    with open(args.csv_file, encoding="utf-8") as f:
        rows = [normalize(r) for r in csv.DictReader(f)]

    token = os.environ.get("FIREFLY_TOKEN")
    is_max = rows and rows[0]["tag"] == "import-max"
    if is_max and token:
        last_date = max(r["date"] for r in rows)
        removed = remove_placeholders(token, last_date, args.dry_run)
        if removed:
            print()

    if args.dry_run:
        account_ids = {src: "<id>" for src in SOURCE_TO_ACCOUNT}
    else:
        if not token:
            sys.exit("Нет токена: export FIREFLY_TOKEN=$(pbpaste)")
        existing = find_asset_accounts(token)
        account_ids = {}
        for src, name in SOURCE_TO_ACCOUNT.items():
            if name not in existing:
                sys.exit(f"Счёт «{name}» не найден в Firefly. Есть: {', '.join(existing)}")
            account_ids[src] = existing[name]

    created = duplicates = skipped = failed = 0
    for row in rows:
        if row["source"] not in account_ids:
            skipped += 1
            print(f"пропуск (источник {row['source']} не сопоставлен): {row['date']} {row['description']}")
            continue
        body = build_transaction(row, account_ids[row["source"]])
        if args.dry_run:
            print(json.dumps(body["transactions"][0], ensure_ascii=False))
            created += 1
            continue
        status, data = api("POST", "/api/v1/transactions", token, body)
        if status == 200:
            created += 1
        elif status == 422 and "Duplicate" in json.dumps(data):
            duplicates += 1
        else:
            failed += 1
            print(f"ошибка HTTP {status}: {row['date']} {row['description']} → {data.get('message', data)}")

    label = "подготовлено" if args.dry_run else "создано"
    print(f"\n{label}: {created} · дубликатов: {duplicates} · пропущено: {skipped} · ошибок: {failed}")


if __name__ == "__main__":
    main()