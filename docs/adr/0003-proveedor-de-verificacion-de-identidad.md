# ADR 0003: Proveedor de verificación de identidad

**Estado:** propuesto (HU-86), pendiente de aprobación

## Contexto

Para interactuar hay que verificar la identidad con un proveedor externo (documento maestro §4.3). TorQ guarda solo estado, fecha y referencia; nunca las imágenes del documento (#18).

## Comparativa

Datos de las páginas de cada proveedor, consultadas el 2026-12-07. Ninguno se ha probado todavía.

| | Didit | Veriff (Essential) | Sumsub (Basic) |
|---|---|---|---|
| Precio por verificación (documento, vida y rostro) | 0,33 USD | 0,80 USD | 1,35 USD |
| Mínimo mensual | Ninguno | 49 USD | 149 USD |
| Gratis | 10 USD de crédito al mes (unas 30), registrando con correo de trabajo | Prueba de 15 días | Prueba de 14 días |
| Documentos dominicanos | Cédula, pasaporte y licencias | Cédula, pasaporte y licencia | Sin confirmar |
| Consulta de la cédula en la JCE | Sí, 0,05 USD | No consultado | No consultado |
| Web / React Native | SDK, iframe o enlace / SDK con plugin de Expo | SDK o enlace / SDK | SDK o enlace / módulo |
| Webhooks firmados | HMAC-SHA256 con marca de tiempo | HMAC-SHA256 | Firma sin confirmar |
| Retención y borrado | Configurable desde 1 mes; borrado por API | 3 meses fijos; borrado por API solo en Premium | Sin confirmar |
| Certificaciones | ISO 27001, SOC 2 Tipo 2, iBeta 1 y 2 | ISO 27001, SOC 2 Tipo II, iBeta 1 y 2 | Sin confirmar |

Fuentes: <https://didit.me/pricing/>, <https://didit.me/solutions/countries/dominican-republic/>, <https://docs.didit.me/integration/webhooks>, <https://didit.me/security-compliance/>, <https://www.veriff.com/plans/self-serve>, <https://www.veriff.com/supported-countries>, <https://sumsub.com/pricing/>.

## Recomendación

**Didit.** Es el más barato, no tiene mínimo mensual, admite la cédula y permite controlar la retención. Alternativa: Veriff.

Los documentos quedan en el proveedor: **no obliga a guardarlos en TorQ**.

## Cómo se integraría

- La API crea la sesión y el usuario la completa en el flujo alojado por Didit (enlace), sin SDK nativo al principio.
- Solo el webhook, con firma y marca de tiempo válidas, cambia el estado.
- La API no descarga ni registra imágenes ni datos del documento.
- El proveedor queda detrás de una interfaz propia para poder cambiarlo.

## Riesgos y pendientes

- Didit cambió su nivel gratis en noviembre de 2026; los precios pueden volver a cambiar.
- Guarda los datos en la UE. La Ley 172-13 pide consentimiento para transferirlos al extranjero: hay que recogerlo de forma expresa y revisarlo con un abogado.
- Antes de #18: probar en su entorno de pruebas con una cédula real, con consentimiento, y confirmar si el crédito gratis cubre la consulta a la JCE.
- El SDK de React Native no funciona en Expo Go. Si se adopta, hará falta un *development build*.
