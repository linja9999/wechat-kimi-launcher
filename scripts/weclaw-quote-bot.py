#!/usr/bin/env python3
"""
WeClaw 微信读书金句机器人
每小时从用户书架中随机选一本书，获取热门划线，发送到微信。

环境变量:
    WEREAD_API_KEY - 微信读书 API Key（从微信读书技能获取）
    WECLAW_API     - WeClaw API 地址（默认 http://127.0.0.1:18011/api/send）
    TO             - 目标微信 ID（格式: xxx@im.wechat）
"""
import json
import os
import random
import sys
import urllib.request

WEREAD_API_KEY = os.environ.get("WEREAD_API_KEY", "")
WECLAW_API = os.environ.get("WECLAW_API", "http://127.0.0.1:18011/api/send")
TO = os.environ.get("TO", "")


def weread_call(payload: dict) -> dict:
    req = urllib.request.Request(
        "https://i.weread.qq.com/api/agent/gateway",
        data=json.dumps(payload).encode(),
        headers={
            "Authorization": f"Bearer {WEREAD_API_KEY}",
            "Content-Type": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read())


def send_wechat(text: str) -> bool:
    req = urllib.request.Request(
        WECLAW_API,
        data=json.dumps({"to": TO, "text": text}).encode(),
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            return resp.status == 200
    except Exception as e:
        print(f"send failed: {e}", file=sys.stderr)
        return False


def main():
    if not WEREAD_API_KEY:
        print("WEREAD_API_KEY not set", file=sys.stderr)
        sys.exit(1)

    if not TO:
        print("TO (wechat id) not set", file=sys.stderr)
        sys.exit(1)

    # 1. 获取书架
    shelf = weread_call({"api_name": "/shelf/sync", "skill_version": "1.0.3"})
    books = shelf.get("books", [])
    albums = shelf.get("albums", [])

    # 合并书籍和有声书
    all_books = []
    for b in books:
        all_books.append({
            "bookId": b.get("bookId"),
            "title": b.get("title", "未知书名"),
            "author": b.get("author", "未知作者"),
        })
    for a in albums:
        info = a.get("albumInfo", {})
        all_books.append({
            "bookId": info.get("albumId"),
            "title": info.get("name", "未知专辑"),
            "author": info.get("authorName", "未知作者"),
        })

    if not all_books:
        send_wechat("📚 书架为空，找不到金句~")
        return

    # 2. 随机选书
    book = random.choice(all_books)
    book_id = book["bookId"]
    book_title = book["title"]
    book_author = book["author"]

    # 3. 获取热门划线
    bm = weread_call({
        "api_name": "/book/bestbookmarks",
        "bookId": book_id,
        "skill_version": "1.0.3",
    })
    items = bm.get("items", [])

    if not items:
        # 尝试获取章节热门划线
        chapters = bm.get("chapters", [])
        if chapters:
            chapter_uid = chapters[0].get("chapterUid", 0)
            bm2 = weread_call({
                "api_name": "/book/bestbookmarks",
                "bookId": book_id,
                "chapterUid": chapter_uid,
                "skill_version": "1.0.3",
            })
            items = bm2.get("items", [])

    if not items:
        send_wechat(f"📖 《{book_title}》\n作者：{book_author}\n\n💡 暂无热门划线")
        return

    # 4. 随机选一条金句
    item = random.choice(items)
    mark_text = item.get("markText", "")
    if not mark_text:
        mark_text = item.get("content", "")

    # 清理文本
    mark_text = mark_text.strip().replace("\n", "\n")

    # 5. 格式化发送
    total_count = bm.get("totalCount", len(items))
    message = f"📖 《{book_title}》\n作者：{book_author}\n\n💡 {mark_text}\n\n—— 来自微信读书热门划线（{total_count} 人划线）"

    if send_wechat(message):
        print(f"Sent quote from {book_title}")
    else:
        print(f"Failed to send quote", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
