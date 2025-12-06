using Images
using FileIO
using ImageBinarization # Importante para algoritmos como Otsu

# 1. Cargar la imagen
# Asegúrate de poner la ruta correcta a tu archivo
ruta_imagen = "C:\\Users\\ferar\\OneDrive\\Escritorio\\MATERIAS PRIMER SEMESTRE MAESTRIA\\NANCY PC\\P2_Examen\\data\\PlantVillage\\Tomato__Tomato_mosaic_virus\\img5.JPG"

if !isfile(ruta_imagen)
    println("Error: No se encuentra el archivo $ruta_imagen")
else
    img = load(ruta_imagen)

    # 2. Preprocesamiento: Convertir a Escala de Grises
    # En Julia, usamos la función Gray.() que convierte píxel a píxel
    img_gray = Gray.(img)

    # --- MÉTODO A: Umbralización Manual (Fija) ---
    # En Julia, esto es una operación lógica directa.
    # Definimos el umbral (recuerda: escala 0 a 1. 0.5 equivale al 127 de OpenCV)
    umbral = 0.5
    
    # El punto '.' antes del '>' significa "haz esto para cada píxel individualmente"
    img_binaria_manual = img_gray .> umbral

    # --- MÉTODO B: Umbralización Automática (Otsu) ---
    # Esta función calcula el umbral óptimo automáticamente.
    # Nota: binarize devuelve una imagen de 0s y 1s.
    img_binaria_otsu = binarize(img_gray, Otsu())

    # 3. Guardar resultados
    save("resultado_gris.png", img_gray)
    save("resultado_manual.png", img_binaria_manual)
    save("resultado_otsu.png", img_binaria_otsu)

    println("Proceso terminado.")
    println("Imagen manual guardada con umbral: $umbral")
    println("Imágenes guardadas en el directorio actual.")
end