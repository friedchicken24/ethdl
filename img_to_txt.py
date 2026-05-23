import cv2
import numpy as np

img = cv2.imread('imgdemo.jpg', cv2.IMREAD_GRAYSCALE)

# 2. Ép về 64x64 pixel (tổng 4096 số) 
img = cv2.resize(img, (64, 64))

# 3. Ghi ra file TXT
with open('image_in.txt', 'w') as f:
    for row in range(img.shape[0]):
        for col in range(img.shape[1]):
            f.write(f"{img[row, col]}\n")

print("Đã tạo image_in.txt")