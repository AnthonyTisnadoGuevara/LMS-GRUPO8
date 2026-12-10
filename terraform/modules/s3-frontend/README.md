# Bucket privado del frontend

El módulo crea el bucket S3 para los artefactos estáticos de la interfaz. Bloquea el acceso público, aplica cifrado SSE-S3, fuerza propiedad del bucket y habilita versionado. No publica archivos ni configura el sitio web público; CloudFront consume el dominio REST del bucket con Origin Access Control.

El nombre global del bucket debe ser aprobado y suministrado como entrada. La política de lectura se agrega junto con la distribución CloudFront para limitar el acceso al origen a esa distribución.
