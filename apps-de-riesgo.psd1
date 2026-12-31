@{
    # Programas que ya no reciben arreglos de seguridad, o versiones con fallas conocidas.
    # Nombre = expresión regular sobre el nombre instalado. Minima = desde qué versión está corregido.
    Revisada = '2026-12-31'
    Programas = @(
        @{ Nombre = '^Adobe Flash Player'; Accion = 'Desinstálelo'; Motivo = 'Adobe lo retiró a finales de 2020.'; Alternativa = 'No necesita nada: los navegadores ya no lo usan.' }
        @{ Nombre = '^QuickTime( \d|$)'; Accion = 'Desinstálelo'; Motivo = 'Apple dejó de corregir la versión de Windows en 2016.'; Alternativa = 'VLC' }
        @{ Nombre = '^Microsoft Silverlight'; Accion = 'Desinstálelo'; Motivo = 'Sin soporte desde octubre de 2021.'; Alternativa = 'No necesita nada.' }
        @{ Nombre = '^Adobe Reader (X|XI|9|8)\b'; Accion = 'Cámbielo'; Motivo = 'Versión sin soporte desde hace años.'; Alternativa = 'Adobe Acrobat Reader actual, o abra los PDF con su navegador' }
        @{ Nombre = '^Java\(TM\)? ?[67]\b|^Java [67] Update'; Accion = 'Desinstálelo'; Motivo = 'Java 6 y 7 ya no reciben arreglos públicos.'; Alternativa = 'Si un programa lo pide, use una versión actual de java.com' }
        @{ Nombre = '^Python 2\.'; Accion = 'Cámbielo'; Motivo = 'Python 2 no recibe arreglos desde enero de 2020.'; Alternativa = 'Python 3 actual' }
        @{ Nombre = '^Microsoft (Office|Visio|Project).*\b(2003|2007|2010|2013|2016|2019|2021)\b'; Accion = 'Cámbielo'; Motivo = 'Sin arreglos de seguridad. Office 2016 y 2019 terminaron en octubre de 2025; Office 2021, en octubre de 2026.'; Alternativa = 'Microsoft 365, Office 2024 o LibreOffice (gratis)' }
        @{ Nombre = '^WinRAR'; Minima = '7.13'; Accion = 'Actualícelo'; Motivo = 'Las versiones anteriores a 7.13 tienen una falla que delincuentes ya usaron (CVE-2025-8088).'; Alternativa = 'WinRAR actual. Windows 11 también abre archivos RAR' }
        @{ Nombre = '^7-Zip'; Minima = '26.02'; Accion = 'Actualícelo'; Motivo = 'Las versiones anteriores a 26.02 tienen fallas al abrir archivos preparados (CVE-2026-14266). No se actualiza solo.'; Alternativa = '7-Zip actual, de 7-zip.org' }
    )
}
