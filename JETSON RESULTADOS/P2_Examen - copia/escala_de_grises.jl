using FileIO      # load, save
using ImageIO     # backend para leer imágenes
using Images      # tipos RGB, Gray, etc.
using Plots       # para hacer los plots

# 1. Cargar la imagen RGB
img = load("C:\\Users\\ferar\\OneDrive\\Escritorio\\MATERIAS PRIMER SEMESTRE MAESTRIA\\NANCY PC\\P2_Examen\\data\\PlantVillage\\Tomato__Tomato_mosaic_virus\\img5.JPG")   # cambia el nombre por tu archivo

println("Tipo de la imagen: ", typeof(img))
println("Tipo de pixel: ", eltype(img))

# 2. Separar los canales
cv = channelview(img)         # cv tiene tamaño (3, alto, ancho)

R = cv[1, :, :]
G = cv[2, :, :]
B = cv[3, :, :]

# 3. Crear imágenes para cada canal (en escala de grises)
R_gray = colorview(Gray, R)
G_gray = colorview(Gray, G)
B_gray = colorview(Gray, B)

# 4. Plot en una sola figura (2x2):
p = plot(
    plot(img,    title = "Imagen RGB", axis = false),
    plot(R_gray, title = "Canal R",    axis = false),
    plot(G_gray, title = "Canal G",    axis = false),
    plot(B_gray, title = "Canal B",    axis = false),
    layout = (2, 2),
    size = (900, 900)
)

# 5. (Opcional) Guardar como imagen PNG
savefig(p, "canales_rgb5.png")
println("Figura guardada como canales_rgb5.png")