# Revisar seguridad

Le dice en palabras sencillas qué tan protegida está su PC con Windows y qué hacer para mejorarla. No necesita saber de seguridad.

Para mantener la PC al día, use también [actualizar-equipos](https://github.com/ricardovargasa2788/actualizar-equipos).

## Así se ve

![Animación de la revisión, paso a paso](imagenes/revisar.gif)

*Es la salida real del programa con datos inventados.*

## Qué gana

- Sabe en un par de minutos si su PC está protegida, sin entrar a los menús de Windows.
- Cada problema viene con qué hacer, en palabras sencillas y en orden de urgencia.
- Se entera de programas viejos que conviene quitar o cambiar.
- Activa los ajustes recomendados sin buscarlos uno por uno.

## Usarlo

1. Descargue la **[última versión](https://github.com/ricardovargasa2788/revisar-seguridad/releases/latest/download/revisar-seguridad.zip)**. Haga clic derecho en el archivo → **Extraer todo**.
2. Doble clic en **REVISAR SEGURIDAD.bat** y responda **Sí** al permiso. **No cambia nada.**
3. Lea el resumen: primero lo urgente, luego lo importante y al final los consejos.
4. Si recomienda ajustes del antivirus, abra **APLICAR RECOMENDACIONES.bat**. Le muestra qué va a activar y pregunta antes.

### Qué esperar

| Al terminar la revisión | Si aplica las recomendaciones |
| --- | --- |
| ![Resumen con lo que hay que corregir](imagenes/resumen.png) | ![Lista de ajustes, pregunta y confirmación](imagenes/aplicar.png) |

También guarda el resultado en la carpeta **Registro seguridad** del Escritorio.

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

- Se probó en una PC con Windows y con un Windows imitado (`pruebas/`). Todavía son pocos equipos: si algo falla, avise en **Issues**.
- La lista de programas es corta y tiene fecha: `apps-de-riesgo.psd1`. **No reemplaza un escáner de vulnerabilidades.**
- No busca virus. Si sospecha de uno, haga un examen completo desde Seguridad de Windows.
- No lo use en equipos del trabajo: los administra la empresa.

## Fuentes

Usa solo información pública:

- [Ajustes de Microsoft Defender](https://learn.microsoft.com/en-us/powershell/module/defender/set-mppreference)
- [Fin de soporte de Office 2016 y 2019](https://www.microsoft.com/microsoft-365/office-2016-2019-end-of-support) y de [Office 2021](https://support.microsoft.com/en-us/office/system-requirements/end-of-support-for-office-2021)
- Fallas de [WinRAR](https://asec.ahnlab.com/en/89550/) y [7-Zip](https://www.bleepingcomputer.com/news/security/update-now-7-zip-fixes-rce-flaw-exploitable-with-malicious-archives/amp/)

Proyecto personal. No representa a Microsoft ni a mi empleador.

Vea qué cambió en cada versión en [CHANGELOG.md](CHANGELOG.md).

Hecho con ayuda de Claude (Anthropic). Licencia [MIT](LICENSE).
