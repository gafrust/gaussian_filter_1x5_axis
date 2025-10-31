import numpy as np
from PIL import Image
import matplotlib.pyplot as plt


def gaussian_filter_1x5_stream(image, coefficients):
    """
    Потоковая фильтрация Гаусса 1x5 с зеркалированием по краям
    Эмулирует работу ПЛИС с построчной обработкой
    """
    height, width = image.shape
    filtered = np.zeros_like(image, dtype=np.float32)

    # Коэффициенты фильтра Гаусса 1x5 (уже заданы)
    coeffs = np.array(coefficients, dtype=np.float32)
    kernel_radius = len(coeffs) // 2  # =2

    # Обрабатываем каждую строку независимо (потоково)
    for y in range(height):
        current_line = image[y, :].astype(np.float32)
        filtered_line = np.zeros(width, dtype=np.float32)

        # Применяем фильтр к каждому пикселю в строке
        for x in range(width):
            # Собираем окно 1x5 с зеркалированием по горизонтали
            window = np.zeros(5, dtype=np.float32)

            for i in range(5):
                pos = x + (i - kernel_radius)

                # Зеркалирование границ
                if pos < 0:
                    pos = -pos  # зеркало слева
                elif pos >= width:
                    pos = 2 * width - pos - 2  # зеркало справа

                window[i] = current_line[pos]

            # Применяем свертку
            filtered_line[x] = np.sum(window * coeffs)

        filtered[y, :] = filtered_line

    # Нормализуем и преобразуем к uint8
    filtered = np.clip(filtered, 0, 255).astype(np.uint8)
    return filtered


def save_raw_image(image, filename):
    """Сохранение изображения в RAW формате"""
    image.tofile(filename)
    print(f"Изображение сохранено как {filename}")


# Основная часть скрипта
if __name__ == "__main__":
    # Заданные коэффициенты фильтра Гаусса 1x5
    gaussian_coeffs = [0.028087, 0.23431, 0.475206, 0.23431, 0.028087]

    print("Коэффициенты фильтра Гаусса 1x5:")
    for i, coeff in enumerate(gaussian_coeffs):
        print(f"  coeff[{i}] = {coeff:.6f}")

    # Чтение RAW файла
    print("\nЧтение исходного изображения...")
    with open('alena_8bit.raw', 'rb') as f:
        # Читаем как 16-bit big endian и берем только младший байт
        data_16bit = np.fromfile(f, dtype='>u2')  # big endian uint16
        data_8bit = (data_16bit & 0xFF).astype(np.uint8)  # берем младшие 8 бит

    # Преобразуем в изображение 640x512
    original_img = data_8bit.reshape(512, 640)

    print(f"Размер изображения: {original_img.shape}")
    print("Применение потокового фильтра Гаусса 1x5...")

    # Применяем фильтр Гаусса
    filtered_img = gaussian_filter_1x5_stream(original_img, gaussian_coeffs)

    # Сохраняем отфильтрованное изображение в RAW
    save_raw_image(filtered_img, 'alena_filtered.raw')

    # Создаем PNG файлы для визуализации
    print("Создание PNG файлов...")

    # Исходное изображение
    Image.fromarray(original_img).save('alena_original.png')

    # Отфильтрованное изображение
    Image.fromarray(filtered_img).save('alena_gaussian_filtered.png')

    # Визуализация для сравнения
    fig, axes = plt.subplots(1, 2, figsize=(12, 6))

    axes[0].imshow(original_img, cmap='gray')
    axes[0].set_title('Исходное изображение')
    axes[0].axis('off')

    axes[1].imshow(filtered_img, cmap='gray')
    axes[1].set_title('После фильтра Гаусса 1x5')
    axes[1].axis('off')

    plt.tight_layout()
    plt.savefig('comparison.png', dpi=150, bbox_inches='tight')
    plt.show()

    print("\nГотово! Созданы файлы:")
    print("  - alena_original.png (исходное изображение)")
    print("  - alena_gaussian_filtered.png (после фильтрации)")
    print("  - alena_filtered.raw (отфильтрованное RAW)")
    print("  - comparison.png (сравнение)")

    # Преобразование коэффициентов в фиксированную точку (для ПЛИС)
    print("\nКоэффициенты в фиксированной точке (Q2.14 формат):")
    coeffs_fixed = [int(coeff * (2 ** 14)) for coeff in gaussian_coeffs]
    for i, (coeff_float, coeff_fixed) in enumerate(zip(gaussian_coeffs, coeffs_fixed)):
        print(f"  coeff[{i}] = {coeff_float:.6f} -> 16'h{coeff_fixed:04X}")