# /gen-semana

Genera el contenido completo de una semana del bootcamp bc-observability.

## Uso

```
/gen-semana <NN>
```

Ejemplo: `/gen-semana 01`

---

## Instrucciones para Claude

1. Lee `CLAUDE.md`, `bootcamp/PLANTILLA-SEMANA.md`, la entrada de la semana `$ARGUMENTS` en `docs/temario.md` y su fila en `docs/proyecto-hilo-conductor.md`. Lee también la solución de la semana anterior en `../bc-instructor/bc-observability/`: es el estado de `mi-tienda/` del que parte esta.
2. Verifica y fija en `docs/stack-versions.md` (fecha y fuente) toda versión nueva que use la semana. Nunca inventes una versión ni un enlace, ni fijes una con menos de 7 días o con avisos de seguridad sin parchear.
3. Escribe `checks.json` **primero** (contrato en `docs/autograding.md`).
4. Genera, en este orden:
   - `README.md` de la semana con su perfil de laboratorio
   - `0-assets/` (los diagramas SVG que la semana necesite, ni uno más ni uno menos, con la paleta de `CLAUDE.md` y enlazados desde la teoría o los labs)
   - `1-teoria/` (1–3 archivos, ≤ 600 palabras de prosa c/u)
   - `2-practicas/README.md` y los 6 labs, cada uno con `README.md` y `starter/`, sin solución
   - `3-proyecto/` con `README.md` y `starter/`; los requisitos verificables son las `descripcion` de `checks.json`, literales. `starter/` es solo la capa nueva que se copia sobre `mi-tienda/` (ver "La tienda" en `CLAUDE.md`)
   - La solución del proyecto, completa, en `../bc-instructor/bc-observability/week-NN-slug/3-proyecto/solucion/`
   - `rubrica-evaluacion.md`
   - `4-recursos/` (ebooks-free, videografia, webgrafia) y `5-glosario/` (alfabético y agrupado por letra). Videos: solo de menos de un año y con fecha; sin mínimo
5. Valida:
   ```bash
   ./scripts/verificar-enlaces.sh
   SOL=../bc-instructor/bc-observability
   rm -rf mi-tienda && cp -r $SOL/week-MM-slug/3-proyecto/solucion mi-tienda   # MM: la semana anterior
   cp -r bootcamp/week-NN-slug/3-proyecto/starter/. mi-tienda/
   ./scripts/verificar-semana.sh NN                     # debe fallar
   ENTREGA=$SOL/week-NN-slug/3-proyecto/solucion ./scripts/verificar-semana.sh NN    # debe pasar
   rm -rf mi-tienda
   ```
6. Mide la RAM del perfil (`docker stats --no-stream`) y actualiza `docs/perfiles-de-laboratorio.md`.
7. Con los archivos nuevos en `git add`, aplica el aviso de uso de IA desde `../bc-instructor/integridad-academica/`: `uv run --no-project aplicar.py bc-observability`.
8. Solo si todo pasa: marca la semana ✅ y enlázala en `bootcamp/README.md`, y actualiza la navegación de la semana anterior.

Tuteo siempre, nunca voseo. Python con uv, Node.js con pnpm. Imágenes con tag fijado, puertos en `127.0.0.1`.

Al terminar, lista los archivos creados y el resultado de las tres validaciones.
