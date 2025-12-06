import os

def renombrar_imagenes(ruta_carpeta):
    archivos = os.listdir(ruta_carpeta)
    
    # Filtrar solo imágenes por extensión
    extensiones = ('.jpg', '.jpeg', '.png', '.bmp', '.gif', '.tiff')
    imagenes = [f for f in archivos if f.lower().endswith(extensiones)]
    
    imagenes.sort()
    contador = 1
    for img in imagenes:
        ext = os.path.splitext(img)[1]
        nuevo_nombre = f"img{contador}{ext}"
        ruta_original = os.path.join(ruta_carpeta, img)
        ruta_nueva = os.path.join(ruta_carpeta, nuevo_nombre)
        
        os.rename(ruta_original, ruta_nueva)
        print(f"{img}  →  {nuevo_nombre}")
        contador += 1

renombrar_imagenes("C:\\Users\\ferar\\OneDrive\\Escritorio\\MATERIAS PRIMER SEMESTRE MAESTRIA\\NANCY PC\\P2_Examen\\data_2\\PlantVillage\\Pepper__bell___Bacterial_spot")