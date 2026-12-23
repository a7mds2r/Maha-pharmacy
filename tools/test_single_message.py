import requests
import json
import time

url = "https://nxauemxxmkxjthjeybpr.supabase.co/functions/v1/notify-admins"
anon_key = __import__("os").environ["SUPABASE_ANON_KEY"]

headers = {
    "Content-Type": "application/json",
    "apikey": anon_key,
    "Authorization": f"Bearer {anon_key}"
}

order_num = f"MH-SINGLE-{int(time.time()) % 10000}"
order_payload = {
    "order_number": order_num,
    "customer_name": "أحمد السيد صقر (تجربة رسالة مفردة)",
    "customer_phone": "01034677545",
    "order_type": "delivery",
    "delivery_address": "قرية بساط كريم الدين - الشارع التجاري الرئيسي",
    "customer_notes": "طلب تجريبي للتحقق من وصول رسالة مفردة واحدة فقط للأدمن بدون أي تكرار",
    "items": [
        {"name": "بانادول إكسترا 500 مجم", "quantity": 2},
        {"name": "فيتامين سي فوار 1000 مجم", "quantity": 1}
    ]
}

print(f"[*] Testing Single Message Notification for Order #{order_num}...")

# First Request
r1 = requests.post(url, headers=headers, json=order_payload)
print(f"Request 1 Status: {r1.status_code}")
print(f"Request 1 Body: {r1.text}\n")

# Immediate Second Request (Simulating simultaneous duplicate trigger)
r2 = requests.post(url, headers=headers, json=order_payload)
print(f"Request 2 Status: {r2.status_code}")
print(f"Request 2 Body: {r2.text}\n")
