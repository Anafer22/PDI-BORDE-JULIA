# IMPORTACIÓN DE PAQUETES
using Images            # Agrupa multiples herramientas para trabajar con matrices.
using FileIO            # Entrada / Salida, Lee y escribe archivos
using ImageMagick       # Necesario para cargar formatos como JPG/PNG
using ImageBinarization # Para el algoritmo de Otsu
using Statistics        # Para mean, std, median
using StatsBase         # Para quantile (p25, p75), paquete avanzado de estadística
using DataFrames        # Para organizar los datos
using CSV               # Para guardar el archivo final

# Funcion encargada de calcular el contraste global
function calcular_global_contrast(gray_img)
    H, W = size(gray_img)
    diffs = Float64[] # Arreglo para guardar las diferencias
    
    # Recorremos la imagen 
    for i in 1:H-1, j in 1:W-1
        # Convertimos a Float64 para asegurar precisión decimal
        val_actual = Float64(gray_img[i, j])
        
        # Diferencia con vecino vertical (abajo)
        vecino_v = Float64(gray_img[i+1, j])
        push!(diffs, abs(val_actual - vecino_v))
        
        # Diferencia con vecino horizontal (derecha)
        vecino_h = Float64(gray_img[i, j+1])
        push!(diffs, abs(val_actual - vecino_h))
    end
    
    # Retornamos el promedio de todas las diferencias encontradas
    return mean(diffs)
end

# ------------------------------------------------------------------------------
# Funcion encargada de procesar el Dataset
# Recorre las carpetas, procesa cada imagen y guarda el CSV
# ------------------------------------------------------------------------------
function generar_dataset_csv(ruta_origen::String, ruta_salida_csv::String)
    df = DataFrame(
        filename        = String[],
        class           = String[],
        mean_gray       = Float64[],
        std_gray        = Float64[],
        min_gray        = Float64[],
        max_gray        = Float64[],
        median_gray     = Float64[],
        p25_gray        = Float64[],
        p75_gray        = Float64[],
        energy_gray     = Float64[],
        local_contrast  = Float64[], 
        white_ratio     = Float64[], 
        black_ratio     = Float64[]  
    )
    println("Iniciando procesamiento en: $ruta_origen")

    # Obtenemos la lista de archivos 
    archivos = []
    try
        # Buscamos en todo el directorio y subdirectorios
        for (root, dirs, files) in walkdir(ruta_origen)
            for file in files
                push!(archivos, joinpath(root, file))
            end
        end
    catch e
        println("Error leyendo directorios: $e")
        return
    end

    # Bucle principal: encargado de procesar imagen por imagen
    for ruta_archivo in archivos
        # Filtramos para procesar solo imágenes válidas
        if !occursin(r"\.(jpg|jpeg|png|bmp|tif)$"i, ruta_archivo) #en este caso son jpg
            continue
        end
        try
            # Cargar la imagen
            img = load(ruta_archivo)

            # Convertimos a escala de grises
            img_gray = Gray.(img)
            # Creamos la matriz de números flotantes (0.0 a 1.0) para los calculos estadísticos
            matriz_gris = Float64.(img_gray)

            # Generamos una imagen binaria (umbralización)
            # Usamos Otsu como método estándar para la binarización
            img_binaria = binarize(img_gray, Otsu())

            # Iniciamos el calculo de estadisticas, donde:
            # matriz_gris: se usa para la intensidad.
            # y 
            # img_binaria: para forma
            
            # Estadísticas de intensidad usando la imagen gris
            val_mean   = mean(matriz_gris)
            val_std    = std(matriz_gris)
            val_min    = minimum(matriz_gris)
            val_max    = maximum(matriz_gris)
            val_energy = mean(matriz_gris .^ 2) # Fórmula: promedio de los cuadrados
            
            # Para mediana y cuartiles necesitamos un vector plano
            vec_gris   = vec(matriz_gris)
            val_median = median(vec_gris)
            val_p25    = quantile(vec_gris, 0.25)
            val_p75    = quantile(vec_gris, 0.75)
            
            val_contrast = calcular_global_contrast(img_gray)

            # Estadísticas binarias donde usamos la imagen binaria (img_binaria)
            total_pixeles = length(img_binaria)
            # Contamos cuántos píxeles son blancos (1)
            conteo_blancos = count(x -> x == 1, img_binaria)
            
            val_white_ratio = conteo_blancos / total_pixeles
            val_black_ratio = 1.0 - val_white_ratio

            # Extraccion de la etiqueta para la clase y la guardamos
            partes = splitpath(ruta_archivo)
            nombre_archivo = partes[end]
            clase = length(partes) > 1 ? partes[end-1] : "SinClase"

            # Agregamos la fila al DataFrame
            push!(df, (
                nombre_archivo, 
                clase, 
                val_mean, val_std, val_min, val_max, 
                val_median, val_p25, val_p75, 
                val_energy, val_contrast, 
                val_white_ratio, val_black_ratio
            ))

        catch e
            println("Saltando archivo corrupto o error en $ruta_archivo: $e")
        end
    end

    # Guardar el archivo CSV
    CSV.write(ruta_salida_csv, df)
    println("--------------------------------------------------")
    println("¡Procesamiento completado con éxito!")
    println("Total de imágenes procesadas: $(nrow(df))")
    println("Archivo guardado en: $ruta_salida_csv")
    
    return df
end

#Iniciamos a correr el codigo, se modifican las rutas a como sea necesario 

# RUTA 1: Dónde están tus imágenes 
ruta_dataset = "C:\\Users\\ferar\\OneDrive\\Escritorio\\P2_Examen\\data\\PlantVillage\\Tomato__Tomato_mosaic_virus" 

# RUTA 2:  DE LA CARPETA DE LAS IMAGENES
# ruta_dataset = "C:\\Users\\ferar\\OneDrive\\Escritorio\\P2_Examen\\data_2\\PlantVillage\\Pepper__bell___Bacterial_spot"

# UBICACION: Dónde quieres que aparezca el CSV
ruta_csv = "C:\\Users\\ferar\\OneDrive\\Escritorio\\P2_Examen\\features_plantvillage_data_1.1.csv"

# Llamada para iniciar todo
datos = generar_dataset_csv(ruta_dataset, ruta_csv)