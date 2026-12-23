import urllib.request
import json
import base64
import io
import time

SUPABASE_URL = "https://nxauemxxmkxjthjeybpr.supabase.co"
ANON_KEY = __import__("os").environ["SUPABASE_ANON_KEY"]

def create_order(customer_name, customer_phone, notes, has_prescription=False):
    url = f"{SUPABASE_URL}/functions/v1/create-order"
    headers = {
        "Content-Type": "application/json",
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {ANON_KEY}"
    }
    payload = {
        "customer_name": customer_name,
        "customer_phone": customer_phone,
        "address": "بساط كريم الدين - بجوار المسجد الكبير",
        "notes": notes,
        "has_prescription": has_prescription,
        "items": [],
        "total": 0.0
    }
    req = urllib.request.Request(url, data=json.dumps(payload).encode('utf-8'), headers=headers, method='POST')
    try:
        with urllib.request.urlopen(req) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            print("Create order response:", data)
            return data
    except urllib.error.HTTPError as e:
        print("Create order HTTP error:", e.code, e.read().decode('utf-8'))
        raise e

def upload_prescription_image(order_id, filename, image_bytes, content_type):
    url = f"{SUPABASE_URL}/functions/v1/upload-prescription"
    boundary = "----WebKitFormBoundary7MA4YWxkTrZu0gW"
    
    body = bytearray()
    # order_id part
    body.extend(f"--{boundary}\r\n".encode('utf-8'))
    body.extend(f'Content-Disposition: form-data; name="order_id"\r\n\r\n'.encode('utf-8'))
    body.extend(f"{order_id}\r\n".encode('utf-8'))
    
    # file part
    body.extend(f"--{boundary}\r\n".encode('utf-8'))
    body.extend(f'Content-Disposition: form-data; name="file"; filename="{filename}"\r\n'.encode('utf-8'))
    body.extend(f"Content-Type: {content_type}\r\n\r\n".encode('utf-8'))
    body.extend(image_bytes)
    body.extend(f"\r\n--{boundary}--\r\n".encode('utf-8'))
    
    headers = {
        "Content-Type": f"multipart/form-data; boundary={boundary}",
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {ANON_KEY}"
    }
    
    req = urllib.request.Request(url, data=bytes(body), headers=headers, method='POST')
    try:
        with urllib.request.urlopen(req) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            print("Upload prescription response:", data)
            return data
    except urllib.error.HTTPError as e:
        print("Upload prescription HTTP error:", e.code, e.read().decode('utf-8'))
        raise e

if __name__ == "__main__":
    print("=== TEST 1: Text-only order with Medicine Names ===")
    order_text = create_order(
        customer_name="أحمد الصقر (تجربة طلب دواء بالاسم)",
        customer_phone="01034677545",
        notes="مطلوب: شريط بنادول أزرق + علبة فوار كتافاست + قطرة توبرين",
        has_prescription=False
    )
    print("Order created:", order_text.get("order", {}).get("order_number"))
    
    time.sleep(2)
    
    print("\n=== TEST 2: Order with Medicine / Prescription Image ===")
    order_img = create_order(
        customer_name="أحمد الصقر (تجربة صورة روشتة وعلبة دواء)",
        customer_phone="01034677545",
        notes="صورة روشتة وعلبة دواء أوميبرال 20",
        has_prescription=True
    )
    order_id = order_img.get("order", {}).get("id")
    order_num = order_img.get("order", {}).get("order_number")
    print(f"Order created: {order_num} (ID: {order_id})")
    
    # Create a small valid test PNG image
    # Minimal 1x1 or small colored PNG
    import struct
    import zlib
    def make_png(width, height, color):
        raw = b"".join(struct.pack("!BBB", *color) * width for _ in range(height))
        # Add filter byte (0) per row
        raw_filtered = bytearray()
        for y in range(height):
            raw_filtered.append(0)
            raw_filtered.extend(raw[y*width*3 : (y+1)*width*3])
        compressed = zlib.compress(bytes(raw_filtered))
        png = bytearray(b"\x89PNG\r\n\x1a\n")
        # IHDR
        ihdr_data = struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0)
        png.extend(struct.pack("!I", len(ihdr_data)))
        png.extend(b"IHDR")
        png.extend(ihdr_data)
        png.extend(struct.pack("!I", zlib.crc32(b"IHDR" + ihdr_data)))
        # IDAT
        png.extend(struct.pack("!I", len(compressed)))
        png.extend(b"IDAT")
        png.extend(compressed)
        png.extend(struct.pack("!I", zlib.crc32(b"IDAT" + compressed)))
        # IEND
        png.extend(struct.pack("!I", 0))
        png.extend(b"IEND")
        png.extend(struct.pack("!I", zlib.crc32(b"IEND")))
        return bytes(png)

    dummy_image = make_png(120, 80, (16, 91, 69)) # Brand green color
    
    # Test uploading with application/octet-stream (simulating camera/gallery raw file)
    print("Uploading simulated prescription photo with application/octet-stream...")
    upload_res = upload_prescription_image(
        order_id=order_id,
        filename="medicine_box_camera_test.jpg",
        image_bytes=dummy_image,
        content_type="application/octet-stream"
    )
    print("Upload result:", upload_res)
    print("\nVerification complete! Check Telegram bot delivery.")
