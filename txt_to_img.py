import cv2
import numpy as np

with open('C:\HDL_ET\image_out.txt', 'r') as f:
    lines = f.readlines()

# Ép kiểu dữ liệu
pixel_data = np.array([int(line.strip()) for line in lines])

# chuẩn hóa nó về 0-255 để mắt người xem được
pixel_data_norm = cv2.normalize(pixel_data, None, 0, 255, cv2.NORM_MINMAX, dtype=cv2.CV_8U)

# Gấp lại thành ảnh 64x64
final_img = pixel_data_norm.reshape((64, 64))

# Lưu ảnh và hiển thị
cv2.imwrite('D:/DO_AN_HDL/anh_ket_qua_Hardware.jpg', final_img)
cv2.imshow('Hardware Output', final_img)
cv2.waitKey(0)