from PIL import Image
import os

# Tamaños de iconos para Android
sizes = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192
}

# Ruta de la imagen original
input_image = 'assets/icon.png'
output_base = 'android/app/src/main/res'

# Cargar la imagen original
img = Image.open(input_image)

# Generar iconos para cada resolución
for folder, size in sizes.items():
    # Crear el directorio si no existe
    output_dir = os.path.join(output_base, folder)
    os.makedirs(output_dir, exist_ok=True)
    
    # Redimensionar la imagen
    resized_img = img.resize((size, size), Image.Resampling.LANCZOS)
    
    # Guardar la imagen
    output_path = os.path.join(output_dir, 'launcher_icon.png')
    resized_img.save(output_path, 'PNG')
    print(f'✓ Generado: {output_path} ({size}x{size})')

print('\n✓ Todos los iconos generados exitosamente!')
