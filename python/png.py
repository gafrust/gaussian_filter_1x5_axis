import numpy as np
from PIL import Image
import matplotlib.pyplot as plt

# Чтение RAW файла
with open('alena_8bit.raw', 'rb') as f:
    # Читаем как 16-bit big endian и берем только младший байт
    data_16bit = np.fromfile(f, dtype='>u2')  # big endian uint16
    data_8bit = (data_16bit & 0xFF).astype(np.uint8)  # берем младшие 8 бит

# Преобразуем в изображение 640x512
img = data_8bit.reshape(512, 640)

# Показываем изображение
plt.imshow(img, cmap='gray')
plt.title('Alena 8-bit Grayscale')
plt.axis('off')
plt.show()

# Сохраняем как PNG
Image.fromarray(img).save('alena_preview.png')
print("Изображение сохранено как alena_preview.png")