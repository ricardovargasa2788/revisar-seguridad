# Revisar seguridad

Le dice en palabras sencillas qué tan protegida está su PC con Windows y qué hacer para mejorarla. No necesita saber de seguridad.

Para mantener la PC al día, use también [actualizar-equipos](https://github.com/ricardovargasa2788/actualizar-equipos).

## Usarlo

1. **Code** → **Download ZIP**. Haga clic derecho en el archivo → **Extraer todo**.
2. Doble clic en **REVISAR SEGURIDAD.bat** y responda **Sí** al permiso. **No cambia nada.**
3. Lea el resumen: primero lo urgente, luego lo importante y al final los consejos.
4. Si recomienda ajustes del antivirus, abra **APLICAR RECOMENDACIONES.bat**. Le muestra qué va a activar y pregunta antes.

## Qué revisa

| Parte | Qué mira |
| --- | --- |
| Antivirus | Que esté encendido, al día y protegido. Reconoce otros antivirus |
| Ajustes del antivirus | Protección en la nube, descargas, programas no deseados y sitios peligrosos |
| Exclusiones | Lugares que el antivirus no revisa. Los virus las usan para esconderse |
| Windows | Firewall, permisos, Escritorio remoto, SMB 1 y cifrado del disco |
| Programas | Los que ya no tienen soporte o tienen fallas conocidas, con una alternativa |

## Qué cambia

Solo **APLICAR RECOMENDACIONES**, y solo si usted responde **S**:

- Activa los ajustes que faltan en el antivirus de Windows. Dos de ellos envían a Microsoft datos y muestras de archivos sospechosos.
- Actualiza sus definiciones, aunque responda que no a los ajustes.

Si usa otro antivirus, no toca nada. Nunca desinstala programas, borra exclusiones ni apaga protecciones.

## Límites

- **Todavía falta probarlo en una PC real.** Se probó con un Windows imitado (`pruebas/`).
- La lista de programas es corta y tiene fecha: `apps-de-riesgo.psd1`. **No reemplaza un escáner de vulnerabilidades.**
- No busca virus. Si sospecha de uno, haga un examen completo desde Seguridad de Windows.
- No lo use en equipos del trabajo: los administra la empresa.

Proyecto personal, basado en documentación pública. No representa a Microsoft ni a mi empleador.

Hecho con ayuda de Claude (Anthropic). Licencia [MIT](LICENSE).
