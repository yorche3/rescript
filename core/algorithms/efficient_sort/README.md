# Efficient Sort — ReScript

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **ReScript**, con un enfoque manual y minimalista.

**ES:** Cuatro ordenamientos comparativos escritos desde cero —quick (Hoare), merge (división y fusión estables), heap (max-heap plano) y rojo-negro (LLRB 2-3 persistente con contador)— sobre `option<array<int>>`, donde `None` es la entrada ausente. Se compila con ReScript 11 y se verifica con **@glennsl/rescript-jest + Jest**; la instalación de dependencias es `npm`.

**EN:** Four comparison sorts written from scratch —quick (Hoare), merge (stable divide-and-merge), heap (flat max-heap), and red-black (persistent counted LLRB 2-3)— over `option<array<int>>`, where `None` is the absent input. It compiles with ReScript 11 and is verified with **@glennsl/rescript-jest + Jest**; dependency install uses `npm`.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `src/efficient_sort.res` | Las cuatro operaciones del contrato, el tipo `rbTree`/`rbNode` y la superficie de prueba del heap y del árbol / The four contract operations, the `rbTree`/`rbNode` type, and the heap/tree test surface |
| `test/efficient_sort_tests.res` | Suite agregada: 4 grupos de ordenamiento, 1 de heap y 1 de árbol / Aggregate suite: 4 sorting groups, 1 heap group, 1 tree group |
| `rescript.json` | Compilador: `src` + `test` (dev), ES modules, compilación in-source con sufijo `.res.mjs` / Compiler: `src` + `test` (dev), ES modules, in-source output with `.res.mjs` suffix |
| `jest.config.js` | Descubrimiento de `test/**/*_tests.res.mjs` y transformación con `babel-jest` / Discovers `test/**/*_tests.res.mjs` and transforms with `babel-jest` |
| `babel.config.js` | Transformación de los `.mjs` generados al Node actual / Transforms the generated `.mjs` files for current Node |
| `package.json` | Script `"test": "rescript && jest"` y dependencias de desarrollo / `"test": "rescript && jest"` script and development dependencies |
| `.gitignore` | Excluye `node_modules/`, `lib/` y los `*.res.mjs` generados / Ignores `node_modules/`, `lib/` and generated `*.res.mjs` |

**Nota de desviación de la estructura / Layout deviation note:**

**ES:** La especificación propone `src/efficient_sort.ext` con `test/efficient_sort_test.ext` y un runner `test/run_tests.ext`. El layout real usa la extensión de ReScript (`.res`), un único archivo de pruebas con el sufijo `_tests` que exige `testMatch` de Jest, y **`npm test`** como runner, de modo que no existe ni hace falta `run_tests`. Los `.res.mjs` son artefactos de compilación in-source y no se versionan.

**EN:** The specification proposes `src/efficient_sort.ext` with `test/efficient_sort_test.ext` and a `test/run_tests.ext` runner. The real layout uses ReScript's extension (`.res`), a single test file with the `_tests` suffix required by Jest's `testMatch`, and **`npm test`** as the runner, so no `run_tests` script exists or is needed. The `.res.mjs` files are in-source build artefacts and are not versioned.

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se configuró manualmente al estilo estándar de ReScript: el manifiesto `package.json` declara el compilador y las dependencias, `rescript.json` fija las fuentes y el formato de salida, y Jest ejecuta los `.mjs` compilados. `npm test` compila antes de ejecutar, así que una fuente que no compila detiene la suite. No se usó ninguna biblioteca de ordenación ni de árboles: `Belt.SortArray` solo aparece en `test/` como oráculo externo para comprobar la permutación ordenada, nunca en `src/`.

**EN:** The project was set up manually in the standard ReScript style: `package.json` declares the compiler and dependencies, `rescript.json` fixes sources and output format, and Jest runs the compiled `.mjs` files. `npm test` compiles before running, so a source that does not compile stops the suite. No sorting or tree library was used: `Belt.SortArray` appears only in `test/` as an external oracle to check the sorted permutation, never in `src/`.

```bash
# Instalar dependencias / Install dependencies
npm install

# Compilar fuentes / Compile sources
npx rescript

# Ejecutar suite de pruebas / Run test suite
npm test
```

## 📄 Configuración clave / Key Configuration

- **`rescript.json`**: fuentes `src` (subdirectorios) y `test` como `dev`; `package-specs.module = "esmodule"`, `in-source: true`, `suffix: ".res.mjs"`; `@glennsl/rescript-jest` como `bs-dev-dependencies`.
- **`jest.config.js`**: `testMatch: ["<rootDir>/test/**/*_tests.res.mjs"]`; `babel-jest` transforma `js`/`mjs` y se permite transformar `rescript` y `@glennsl/rescript-jest` dentro de `node_modules`.
- **`package.json`**: `"test": "rescript && jest"` garantiza la compilación previa; `jest`, `babel-jest`, `@babel/preset-env`, `@rescript/core`, `@glennsl/rescript-jest` y `rescript` son `devDependencies`.

## 🚀 Compilación y ejecución / Build & Run

```bash
npx rescript
npm test
```

**Salida real / Actual output:**

```text
> efficient_sort@1.0.0 test
> rescript && jest

>>>> Start compiling
Dependency on @glennsl/rescript-jest
rescript: [1/5] src/jest.iast
rescript: [2/5] src/jest.ast
rescript: [3/5] src/jest.d
rescript: [4/5] src/jest.cmi
rescript: [5/5] src/jest.cmj
rescript: [1/7] jest.cmj
rescript: [2/7] jest.cmi
rescript: [3/7] jest.res
rescript: [4/7] jest.resi
rescript: [5/7] jest.cmt
rescript: [6/7] jest.cmti
rescript: [7/7] install.stamp
Dependency Finished
rescript: [1/6] src/efficient_sort.ast
rescript: [2/6] test/efficient_sort_tests.ast
rescript: [3/6] src/efficient_sort.d
rescript: [4/6] test/efficient_sort_tests.d
rescript: [5/6] src/efficient_sort.cmj
rescript: [6/6] test/efficient_sort_tests.cmj
>>>> Finish compiling 114 mseconds
PASS test/efficient_sort_tests.res.mjs
  quickSort
    ✓ quickSort should sort an unordered sequence (2 ms)
...
  RedBlackTree
    ✓ rbEmpty should be an empty valid tree
    ✓ rbInsert should keep every invariant after each insertion for a left rotation
    ✓ rbInsert should keep every invariant after each insertion for a right rotation and colors
    ✓ rbInsert should keep every invariant after each insertion for combined rotations
    ✓ rbInsert should keep every invariant after each insertion for propagation
    ✓ rbInsert should keep every invariant after each insertion for propagation in reverse
    ✓ rbInsert should keep every invariant after each insertion for counters for duplicates

Test Suites: 1 passed, 1 total
Tests:       141 passed, 141 total
Snapshots:   0 total
Time:        0.317 s, estimated 1 s
Ran all test suites.
```

**ES:** La lista completa de las 141 pruebas se conserva sin recortes en el acta [`docs/evidence/algorithms/efficient_sort/rescript.md`](../../../../docs/evidence/algorithms/efficient_sort/rescript.md); aquí se copian el bloque de compilación y las líneas finales de la última ejecución real. `...` marca las líneas intermedias no reproducidas, no una edición del texto.

**EN:** The full list of the 141 tests is kept verbatim in the record [`docs/evidence/algorithms/efficient_sort/rescript.md`](../../../../docs/evidence/algorithms/efficient_sort/rescript.md); the compilation block and the final lines of the last real run are copied here. `...` marks the unreproduced middle lines, not an edit of the text.

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quickSort` | `option<array<int>> → option<array<int>>` | `O(n log n)` promedio / average, `O(n²)` peor / worst; pila `O(log n)` | Hoare con pivote central, in-place: devuelve el **mismo** array (`===`) / Hoare with middle pivot, in-place: returns the **same** array (`===`) |
| `mergeSort` | `option<array<int>> → option<array<int>>` | `O(n log n)` en todos los casos / in all cases; buffer `O(n)` | Estable (izquierda gana en igualdad); array **nuevo** y entrada intacta, también vacío/singleton / Stable (left wins ties); **new** array, input untouched, also for empty/singleton |
| `heapSort` | `option<array<int>> → option<array<int>>` | `O(n log n)` peor / worst; construcción `O(n)`; auxiliar `O(1)` | Max-heap plano sobre el array recibido, `siftDown` iterativo, in-place / Flat max-heap over the received array, iterative `siftDown`, in-place |
| `redBlackTreeSort` | `option<array<int>> → option<array<int>>` | Inserción `O(n log d)`, emisión `Θ(n)`; nodos `O(d)` | LLRB 2-3 persistente con contador; array **nuevo** y entrada intacta / Persistent counted LLRB 2-3; **new** array, input untouched |
| `heapBuild` *(superficie de prueba / test surface)* | `option<array<int>> → option<array<int>>` | `O(n)` | Construcción bottom-up in-place; `None` si el argumento es `None` / Bottom-up in-place build; `None` for `None` |
| `siftDown` *(superficie de prueba / test surface)* | `(option<array<int>>, n, root) → option<array<int>>` | `O(log n)` | Descenso iterativo sobre el prefijo `[0, n)`; `None` si `n < 1`, `n > length`, `root < 0` o `root >= n` / Iterative descent over prefix `[0, n)`; `None` on invalid bounds |
| `rbEmpty` *(superficie de prueba / test surface)* | `unit → rbTree` | `O(1)` | Árbol vacío compartido (`Empty`) / Shared empty tree (`Empty`) |
| `rbInsert` *(superficie de prueba / test surface)* | `(rbTree, int) → rbTree` | `O(log d)` | Inserción completa: repara rotaciones/colores y ennegrece la raíz / Completed insertion: repairs rotations/colors and blackens the root |
| `rbToSequence` *(superficie de prueba / test surface)* | `rbTree → array<int>` | `Θ(n)` | Emisión in-order que repite cada clave según su contador / In-order emission repeating each key per its count |
| `rbTree`, `rbNode`, `color` | tipos públicos / public types | — | `Empty \| Node(rbNode)`; `rbNode = {key, count, color, left, right}` / `Empty \| Node(rbNode)`; `rbNode = {key, count, color, left, right}` |

**ES:** `quickSort` y `heapSort` reciben un `Some(a)`, ordenan `a` en el sitio y devuelven `Some(a)`; `mergeSort` y `redBlackTreeSort` devuelven `Some(b)` con `b !== a` e `a` intacto. En los cuatro, `None` entra y sale como `None`, mientras que `Some([])` es una secuencia **presente** que devuelve otra secuencia presente vacía. La superficie de prueba (`heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence` y el tipo `rbTree` con sus constructores visibles) existe porque la suite debe comprobar invariantes internas del heap y del árbol; no añade búsqueda, borrado ni una cola de prioridad completa, y los cuatro algoritmos son la única API de dominio.

**EN:** `quickSort` and `heapSort` receive `Some(a)`, sort `a` in place and return `Some(a)`; `mergeSort` and `redBlackTreeSort` return `Some(b)` with `b !== a` and `a` untouched. In all four, `None` goes in and comes out as `None`, whereas `Some([])` is a **present** sequence returning another present empty sequence. The test surface (`heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence`, and the `rbTree` type with visible constructors) exists because the suite must check internal heap and tree invariants; it adds no search, deletion, or full priority queue, and the four algorithms remain the only domain API.

### Quick sort: partición de Hoare / Hoare partitioning

**ES:** La idea es elegir un pivote y dejar a su izquierda lo que no es mayor y a su derecha lo que no es menor; el pivote queda separando dos subproblemas que se ordenan por separado. El pivote se toma del índice central (`arr[low + (high - low) / 2]`) y **no se mueve durante la partición**: `i` avanza mientras el valor es menor que el pivote, `j` retrocede mientras es mayor, y solo se intercambian `arr[i]` y `arr[j]` cuando `i < j`. La partición termina con `low <= j < high` y garantiza que `arr[low..j] <= pivote <= arr[j+1..high]`, que es la invariante que hace correcta la recursión. La terminación viene de que cada intercambio acerca `i` y `j` y de que `quickSortRange` reduce el rango; se recurre **solo la partición menor** y se itera la mayor, de modo que la pila viva es `O(log n)` aun en el peor caso. El coste esperado es `O(n log n)` con entradas bien distribuidas; un pivote central determinista sigue admitiendo `O(n²)` en el peor caso, sin que eso cambie el contrato.

**EN:** The idea is to pick a pivot, leave on its left what is not greater and on its right what is not smaller, so the pivot splits two independently sorted subproblems. The pivot is taken from the middle index (`arr[low + (high - low) / 2]`) and **does not move during partitioning**: `i` advances while the value is below the pivot, `j` retreats while it is above, and `arr[i]`/`arr[j]` are swapped only when `i < j`. Partitioning ends with `low <= j < high` and guarantees `arr[low..j] <= pivot <= arr[j+1..high]`, the invariant that makes the recursion correct. Termination follows because each swap brings `i` and `j` together and `quickSortRange` shrinks the range; it recurses **only into the smaller partition** and iterates the larger, so live stack is `O(log n)` even in the worst case. Expected cost is `O(n log n)` on well-distributed inputs; a deterministic middle pivot still admits `O(n²)` in the worst case, without changing the contract.

**Ejemplo razonado / Worked example — `[3, 1, 2]`:** `low = 0`, `high = 2`, pivote `arr[1] = 1`. `i` se detiene en `0` (`3 < 1` es falso) y `j` retrocede de `2` a `1` (`2 > 1` es verdadero y luego `1 > 1` es falso). Como `i < j`, se intercambian `arr[0]` y `arr[1]` → `[1, 3, 2]`, `i = 1`, `j = 0`; ahora `i >= j` y la partición devuelve `j = 0`. Se ordena `[0, 0]` (nada) y luego `[1, 2]`: pivote `arr[1] = 3`, `i = 1` no avanza, `j = 2` no retrocede, se intercambian `arr[1]` y `arr[2]` → `[1, 2, 3]` y la partición devuelve `1`. Resultado `[1, 2, 3]`.

### Merge sort: mitades y fusión / Halving and merging

**ES:** La idea es dividir la secuencia en dos mitades, ordenar cada una y fusionarlas tomando siempre la cabeza menor. `splitAtHalf` parte la lista en un solo recorrido contando hasta `length / 2`; `mergeAcc` acumula las cabezas elegidas en una lista **invertida** y `reverseOnto` la vuelca sobre el resto pendiente, de modo que la fusión no concatena listas repetidamente y cuesta `O(k)` por nivel. La invariante de la fusión es que `reversed` contiene, en orden inverso, los elementos ya emitidos y que ambos restos siguen ordenados; en igualdad gana la izquierda (`x <= y`), lo que hace el algoritmo **estable**. La terminación es la de la recursión estructural sobre listas de longitud estrictamente menor y la del consumo de `left`/`right`. Cada nivel cuesta `O(n)` y hay `O(log n)` niveles, así que el tiempo es `O(n log n)` en todos los casos; la lista fusionada y la conversión `Array.to_list`/`Array.of_list` son el buffer auxiliar `O(n)` de la referencia. El array de entrada nunca se modifica: el resultado se construye desde cero, incluso para cero o un elemento.

**EN:** The idea is to split the sequence into halves, sort each, and merge them always taking the smaller head. `splitAtHalf` splits the list in a single pass counting up to `length / 2`; `mergeAcc` accumulates the chosen heads in a **reversed** list and `reverseOnto` pours it onto the pending remainder, so merging never concatenates lists repeatedly and costs `O(k)` per level. The merge invariant is that `reversed` holds, in reverse order, the elements already emitted and that both remainders stay sorted; ties go left (`x <= y`), which makes the algorithm **stable**. Termination is structural recursion on strictly shorter lists plus consumption of `left`/`right`. Each level costs `O(n)` across `O(log n)` levels, so time is `O(n log n)` in all cases; the merged list and the `Array.to_list`/`Array.of_list` conversions are the `O(n)` auxiliary buffer of the reference. The input array is never modified: output is built from scratch, even for zero or one element.

**Ejemplo razonado / Worked example — `[4, 1, 3, 2]`:** `splitAtHalf` da `[4, 1]` y `[3, 2]`, y cada mitad se parte en elementos sueltos. Fusionar `[4]` con `[1]`: `4 <= 1` es falso, se acumula `1` y queda `([4], [])`, que `reverseOnto([1], [4])` convierte en `[1, 4]`; igualmente `[3]` y `[2]` producen `[2, 3]`. La fusión final compara `1 <= 2` (emite `1`), `4 <= 2` (emite `2`), `4 <= 3` (emite `3`) y termina volcando `[4]`: `[1, 2, 3, 4]`.

### Heap sort: max-heap plano / Flat max-heap

**ES:** La idea es ver el array como un árbol binario implícito —hijo izquierdo de `i` en `2i+1`, derecho en `2i+2`— donde cada padre es mayor o igual que sus hijos. Con esa propiedad, la raíz es el máximo; intercambiarla con la última posición del prefijo activo y reducir el prefijo deja el máximo en su lugar definitivo, y el sufijo crece ordenado. `heapBuild` construye el montículo de abajo arriba empezando en el último padre (`n / 2 - 1`) y bajando hasta `0`: los subárboles ya son montículos y cada `siftDown` es `O(log n)`, pero la suma de alturas da `O(n)`, no `O(n log n)`. `siftDown` es iterativo (no recursivo) y solo desciende mientras el nodo tenga al menos un hijo (`current < n/2`), comparando primero el hijo izquierdo y luego el derecho **solo si existe** (`right < n`), lo que cubre el caso de un nodo con solo hijo izquierdo. La invariante es `padre >= hijos` en el prefijo `[0, n)`; tras cada extracción se restaura con un único `siftDown` desde la raíz y el sufijo `[n, length)` queda ordenado y con todos sus valores `>=` los del prefijo. Termina porque cada `siftDown` baja de nivel y cada extracción reduce `last`. El tiempo es `O(n log n)` en el peor caso, la construcción `O(n)`, y el auxiliar es `O(1)` porque todo ocurre sobre el array recibido, que se devuelve como el mismo contenedor.

**EN:** The idea is to view the array as an implicit binary tree —left child of `i` at `2i+1`, right at `2i+2`— where every parent is greater than or equal to its children. With that property the root is the maximum; swapping it with the last position of the active prefix and shrinking the prefix leaves the maximum in its final place, and the sorted suffix grows. `heapBuild` builds bottom-up from the last parent (`n / 2 - 1`) down to `0`: subtrees are already heaps and each `siftDown` is `O(log n)`, yet the sum of heights gives `O(n)`, not `O(n log n)`. `siftDown` is iterative (not recursive) and descends only while the node has at least one child (`current < n/2`), comparing the left child first and the right child **only when it exists** (`right < n`), which covers a node with only a left child. The invariant is `parent >= children` over the prefix `[0, n)`; after each extraction one `siftDown` from the root restores it, and the suffix `[n, length)` is sorted with all its values `>=` those of the prefix. It terminates because each `siftDown` descends a level and each extraction shrinks `last`. Time is `O(n log n)` worst case, construction is `O(n)`, and auxiliary space is `O(1)` because everything happens on the received array, returned as the same container.

**Ejemplo razonado / Worked example — `[2, 1, 3]`:** `heapBuild` arranca en `n/2 - 1 = 0`; `siftDown(arr, 3, 0)` compara los hijos `1` y `3`, elige el derecho y los intercambia → `[3, 1, 2]`. La extracción intercambia `arr[0]` y `arr[2]` → `[2, 1, 3]` y llama `siftDown(arr, 2, 0)`: con `n = 2` el nodo `0` tiene solo hijo izquierdo (`1`), que no lo supera, así que se detiene. La última extracción intercambia `arr[0]` y `arr[1]` → `[1, 2, 3]` y `siftDown(arr, 1, 0)` no tiene hijos. Resultado `[1, 2, 3]` con el sufijo ya ordenado en cada paso.

### Árbol rojo-negro LLRB 2-3 / LLRB 2-3 red-black tree

**ES:** La idea es mantener un árbol de búsqueda binaria balanceado donde cada nodo guarda una clave, un **contador** de repeticiones, un color y dos hijos; las claves menores van a la izquierda y las mayores a la derecha en todo el subárbol, y los duplicados no crean nodos nuevos sino que incrementan el contador. El balance se restaura con **rotaciones y recoloración**, nunca con `siftDown`: tras insertar, `insertNode` aplica en orden (1) rotación izquierda si el enlace derecho es rojo y el izquierdo no, (2) rotación derecha si hay dos enlaces rojos izquierdos seguidos, y (3) inversión de colores si ambos hijos son rojos. `rbInsert` ennegrece la raíz, de modo que al terminar cada inserción se cumplen las invariantes: raíz negra, hojas ausentes negras, ningún nodo rojo con hijo rojo, igual altura negra en todos los caminos y **ningún enlace rojo inclinado a la derecha** (LLRB 2-3). La versión es **persistente**: cada inserción reconstruye solo el camino recorrido y comparte los subárboles no tocados, por lo que la entrada y los árboles anteriores quedan intactos. Con `d` claves distintas y `n` valores hay `O(d)` nodos, cada inserción cuesta `O(log(d + 1))` y la emisión `Θ(n)` porque `rbEmit` recorre derecha → nodo → izquierda anteponiendo a la lista (nunca concatena) y `prependCopies` repite la clave según su contador. La terminación de `insertNode` es estructural sobre el árbol (siempre baja por una rama) y la de `prependCopies` sobre `times`.

**EN:** The idea is to keep a balanced binary search tree where each node stores a key, a repetition **count**, a color, and two children; smaller keys go left and larger keys right over the whole subtree, and duplicates do not create new nodes but increase the count. Balance is restored with **rotations and recolouring**, never `siftDown`: after insertion, `insertNode` applies in order (1) a left rotation if the right link is red and the left is not, (2) a right rotation if two consecutive red left links appear, and (3) a colour flip if both children are red. `rbInsert` blackens the root, so after every completed insertion the invariants hold: black root, absent leaves black, no red node with a red child, equal black height on every path, and **no right-leaning red link** (LLRB 2-3). The version is **persistent**: each insertion rebuilds only the traversed path and shares untouched subtrees, so the input and earlier trees stay intact. With `d` distinct keys and `n` values there are `O(d)` nodes, each insertion costs `O(log(d + 1))`, and emission is `Θ(n)` because `rbEmit` walks right → node → left prepending to a list (never concatenating) and `prependCopies` repeats the key per its count. `insertNode` terminates structurally on the tree (it always descends one branch) and `prependCopies` on `times`.

**Ejemplo razonado / Worked example — `[1, 2]` y `[3, 2, 1]`:** Insertar `1` crea un nodo rojo y `rbInsert` lo ennegrece: raíz negra `1`. Insertar `2` lo coloca como hijo derecho rojo; como el enlace derecho es rojo y el izquierdo está ausente (negro), la rotación izquierda deja `2` como raíz negra con `1` como hijo izquierdo rojo, sin enlace rojo derecho, y la emisión da `[1, 2]`. En `[3, 2, 1]`, tras `3` (raíz negra) y `2` (hijo izquierdo rojo), insertar `1` produce dos enlaces rojos izquierdos seguidos: la rotación derecha sube `2`, y como sus dos hijos (`1` y `3`) son rojos, la inversión de colores deja `2` raíz negra con hijos negros; la emisión da `[1, 2, 3]`. Con `[2, 2, 1, 3, 2]` el contador del nodo `2` llega a `3` y la emisión repite `2` tres veces.

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Quick y heap **in-place** sobre `array<int>` mutable / Quick and heap **in-place** on a mutable `array<int>` | Convertir a lista persistente y devolver una secuencia nueva / Convert to a persistent list and return a new sequence | El contrato pide acceso e intercambio `O(1)` y conservar la identidad del contenedor; el array de ReScript da ambas cosas y evita el `O(n)` extra de copia que la especificación solo autoriza en V2/V4. / The contract asks for `O(1)` access and swapping plus container identity; ReScript's array provides both and avoids the extra `O(n)` copy the specification only allows in V2/V4. |
| Merge sobre `list<int>` con acumulador invertido / Merge over `list<int>` with a reversed accumulator | Fusionar directamente sobre arrays con índices / Merge directly over arrays with indices | La lista persistente hace la fusión estructural y estable sin índices fuera de rango, y `reverseOnto` mantiene `O(k)` por fusión; el `O(n)` de conversión ya era el buffer auxiliar del contrato. / The persistent list makes merging structural and stable without out-of-range indices, and `reverseOnto` keeps `O(k)` per merge; the `O(n)` conversion was already the contract's auxiliary buffer. |
| Árbol como tipo suma `Empty \| Node(rbNode)` / Tree as the sum type `Empty \| Node(rbNode)` | `option<rbNode>` o registro con centinela / `option<rbNode>` or a sentinel record | `Empty` es la hoja ausente negra y `isRed(Empty) = false` sin punteros nulos; el tipo hace imposible un nodo sin color o sin hijos, y permite que `test/` inspeccione la estructura. / `Empty` is the absent black leaf and `isRed(Empty) = false` without null pointers; the type makes a node without colour or children impossible and lets `test/` inspect the structure. |
| Inserción LLRB **persistente** con contador / **Persistent** counted LLRB insertion | Árbol mutable con reparación in-place / Mutable tree with in-place repair | El contrato pide que la entrada y los contenedores previos no cambien; compartir los subárboles intactos da `O(log d)` por inserción sin copiar el árbol y conserva los duplicados en `count`. / The contract requires input and previous containers to stay unchanged; sharing untouched subtrees gives `O(log d)` per insertion without copying the tree and keeps duplicates in `count`. |
| Emisión derecha → nodo → izquierda anteponiendo / Emit right → node → left by prepending | Recorrer izquierda → nodo → derecha y concatenar / Walk left → node → right and concatenate | Anteponer a una lista es `O(1)` y el recorrido invertido produce el orden ascendente en `Θ(n)` sin concatenaciones repetidas. / Prepending to a list is `O(1)` and the reversed walk yields ascending order in `Θ(n)` without repeated concatenation. |
| Superficie de prueba pública para heap y árbol / Public test surface for heap and tree | Ocultar `siftDown`, `heapBuild` y `rbTree`, y comprobar solo el resultado ordenado / Hide `siftDown`, `heapBuild` and `rbTree`, and check only the sorted output | La suite debe verificar `padre >= hijos` tras construir y tras cada extracción, y las invariantes tras **cada** inserción; un in-order de enteros solo prueba orden, no balance. / The suite must check `parent >= children` after building and after each extraction, and the invariants after **each** insertion; an integer in-order only proves ordering, not balance. |
| Suite agregada en un archivo con seis `describe` / Aggregate suite in one file with six `describe` groups | Un archivo por algoritmo / One file per algorithm | Cada grupo aísla sus fixtures y comparte los helpers de aserción; el runner descubre el archivo y propaga cualquier fallo, sin coste extra de mantenimiento. / Each group isolates its fixtures and shares the assertion helpers; the runner discovers the file and propagates any failure, with no extra maintenance cost. |

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` como ausencia conceptual / `absent` as conceptual absence | `option<array<int>>`: `None` es ausente y `Some([])` es vacío presente / `option<array<int>>`: `None` is absent and `Some([])` is present empty | ReScript no tiene `null` para `array<int>`; `Option` es la restricción del lenguaje que permite distinguir ausencia de una secuencia válida vacía, y se declara aquí y en _Indicadores de fallo_. / ReScript has no `null` for `array<int>`; `Option` is the language restriction that distinguishes absence from a valid empty sequence, declared here and under _Failure indicators_. |
| `quick_sort(arr)` / `merge_sort(arr)` / `heap_sort(arr)` / `red_black_tree_sort(arr)` | `quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort` | Convención camelCase de ReScript para funciones y módulos; un archivo `.res` ya es el módulo `Efficient_sort`. / ReScript's camelCase convention for functions and modules; a `.res` file already is the `Efficient_sort` module. |
| `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, `test/run_tests.ext` | `src/efficient_sort.res`, `test/efficient_sort_tests.res`, `npm test` | `.res` es la extensión real del lenguaje; el sufijo `_tests` lo exige `testMatch` de Jest y `npm test` ejecuta `rescript && jest` como runner nativo, sin script wrapper. / `.res` is the language's real extension; the `_tests` suffix is required by Jest's `testMatch` and `npm test` runs `rescript && jest` as the native runner, with no wrapper script. |
| Rodajas o arrays indexados para el árbol rojo-negro / Slices or indexed arrays for the red-black tree | Nodos enlazados `rbTree`/`rbNode` con `Empty` y campos `key`, `count`, `color`, `left`, `right` | La especificación exige el nodo propio con contador y color; el tipo suma persistente es la representación idiomática en ReScript y permite compartir subárboles. / The specification requires its own node with count and colour; the persistent sum type is the idiomatic representation in ReScript and allows subtree sharing. |
| `heap_build`/`sift_down` y `rb_insert`/`rb_to_sequence` como procedimientos internos / internal procedures | Helpers públicos `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence` | La suite está en un módulo separado (`test/`) que solo ve símbolos públicos; la especificación autoriza esta superficie mínima de prueba para verificar invariantes sin un `is_valid()` opaco. / The suite lives in a separate module (`test/`) that only sees public symbols; the specification authorises this minimal test surface to verify invariants without an opaque `is_valid()`. |
| Merge y rojo-negro devuelven una **secuencia nueva** / Merge and red-black return a **new sequence** | `mergeSort` reconstruye desde listas y `redBlackTreeSort` emite desde el árbol persistente / `mergeSort` rebuilds from lists and `redBlackTreeSort` emits from the persistent tree | Ninguno modifica el array recibido, ni siquiera con cero o un elemento; las pruebas comprueban `out !== input` y la entrada intacta en los 14 casos. / Neither modifies the received array, not even with zero or one element; tests check `out !== input` and the untouched input in all 14 cases. |

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| Entrada ausente / Absent input (`quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort`) | `None` en lugar de una secuencia / `None` instead of a sequence | `None` | `quickSort(None) == None` |
| `quickSort`, `heapSort` | Secuencia presente vacía `/` present empty sequence | No es fallo: `Some([])` / Not a failure: `Some([])` | `heapSort(Some([])) == Some([])` |
| `mergeSort`, `redBlackTreeSort` | Secuencia presente vacía o de un elemento / Present empty or single-element sequence | No es fallo: devuelve **otro** `Some` / Not a failure: returns **another** `Some` | `mergeSort(Some([1])) == Some([1])` con `out !== input` / with `out !== input` |
| `siftDown` | Límites inválidos: `n < 1`, `n > length`, `root < 0`, `root >= n` / Invalid bounds | `None` (sin mutar el array) / `None` (array untouched) | `siftDown(Some([1, 2]), 0, 0) == None` |
| `siftDown` / `heapBuild` | Argumento ausente / Absent argument | `None` | `heapBuild(None) == None` |
| `rbEmpty`, `rbInsert`, `rbToSequence` | No tienen caso de fallo: son totales sobre `rbTree` / No failure case: total over `rbTree` | No aplica / Not applicable | `rbInsert(rbEmpty(), 5)` siempre devuelve un árbol / always returns a tree |
| Entrada nula del lenguaje / Language null input | No representable: `option<array<int>>` no admite `null` / Not representable: `option<array<int>>` does not accept `null` | No representable / Not representable | El caso se omite y se declara en _Adaptaciones idiomáticas_ / The case is omitted and declared under _Idiomatic adaptations_ |

## ✅ Cobertura de pruebas / Test coverage

**ES:** Mapa `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`: los cuatro algoritmos comparten las 11 filas de la tabla de la especificación (grupos `describe("quickSort")`, `"mergeSort"`, `"heapSort"`, `"redBlackTreeSort"`, generados en `test/efficient_sort_tests.res:117` a partir de la tabla de fixtures de `:46`); el heap añade su grupo `describe("Heap")` (`:182`) y el árbol `describe("RedBlackTree")` (`:252`). Cada fila se comprueba en los cuatro algoritmos, más una comprobación de propiedad por caso, más las cuatro comprobaciones de ausencia, lo que da 128 pruebas de ordenamiento; 6 de heap y 7 de árbol completan **141** en `test/efficient_sort_tests.res` ejecutadas por `npm test` (Jest).

**EN:** Map `unit/variant → applicable cases → logical group → file/suite → runner`: all four algorithms share the specification table's 11 rows (groups `describe("quickSort")`, `describe("mergeSort")`, `describe("heapSort")`, `describe("redBlackTreeSort")`, generated at `test/efficient_sort_tests.res:117` from the fixture table at `:46`); heap adds `describe("Heap")` (`:182`) and the tree `describe("RedBlackTree")` (`:252`). Every row runs on all four algorithms, plus one ownership check per case, plus the four absence checks, giving 128 sorting tests; 6 heap and 7 tree tests complete **141** in `test/efficient_sort_tests.res`, run by `npm test` (Jest).

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence `[12, 11, 13, 5, 6, 7]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort an unordered sequence` en los cuatro grupos + propiedad por caso. |
| Secuencia con duplicados / Duplicates `[4, 10, 3, 5, 1, 4]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort a sequence with duplicates`; frecuencias preservadas por `isSortedPermutation`. |
| Todos iguales / All equal `[5, 5, 5]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort all equal elements`. |
| Ascendente / Ascending `[1, 2, 3, 4, 5]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort an ascending sequence`. |
| Ordenada inversamente / Reverse-ordered `[9, 8, 7, 6, 5, 4]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort a reverse-ordered sequence`. |
| Tamaño impar y par / Odd and even `[3, 1, 2]`, `[4, 2, 1, 3]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | Dos fixtures separados: `an odd sized sequence` y `an even sized sequence`. |
| Secuencia con negativos / Negatives `[0, -5, 7, -2, 3]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort a sequence with negatives`; el dominio incluye enteros negativos. |
| Dos elementos / Two elements `[2, 1]`, `[1, 2]`, `[1, 1]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | Tres fixtures: `two elements descending`, `two elements ascending`, `two equal elements`. |
| Negativos repetidos / Repeated negatives `[-1, 0, -1]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `should sort repeated negatives`; `-1` es dato válido, no centinela. |
| Un solo elemento y vacía / Single element and empty `[1]`, `[]` | Sí / Yes | `efficient_sort_tests.res:46`, `:117` | `a single element` y `an empty sequence`; merge/rojo-negro devuelven otro contenedor también aquí. |
| Entrada ausente / Absent input, si es representable / if representable | Sí / Yes | `efficient_sort_tests.res:129` | `should return absent for an absent input` (`None → None`) y tres pruebas que separan `None` de `Some([])`, `Some([0])` y `Some([-1])` (`:130`–`:132`). |
| Heap: `padre >= hijos` tras construir y cada extracción / parent >= children after build and each extraction *(nota de la especificación / specification note)* | Sí / Yes | `efficient_sort_tests.res:182`–`:201` | Tres tamaños (par, impar y último padre con solo hijo izquierdo); comprueba también sufijo ordenado y prefijo `<=` sufijo. |
| Árbol: invariantes tras cada inserción / invariants after each insertion *(nota de la especificación / specification note)* | Sí / Yes | `efficient_sort_tests.res:252`–`:268` | Seis escenarios LLRB `[1,2]`, `[3,2,1]`, `[3,1,2]`, propagación y su inversa, y contadores; `inspect`/`checkTree` viven en `test/`. |

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Ninguna / None | — | Los cuatro algoritmos son manuales, conservan duplicados y negativos, distinguen `None` de `Some([])` y cumplen las cotas de referencia; el `O(n²)` peor de quick es la cota declarada, no un incumplimiento. / All four algorithms are manual, preserve duplicates and negatives, distinguish `None` from `Some([])`, and meet the reference bounds; quick's `O(n²)` worst case is the declared bound, not a violation. |

## 📝 Notas de implementación / Implementation Notes

- **Ausencia y validación / Absence and validation:** las cuatro operaciones comprueban `None` **antes** de leer longitud o contenido y nunca lanzan excepciones por validar la entrada; la ausencia se representa con `Option` por restricción del lenguaje, no con un centinela como `-1` ni con la cadena `"absent"` / the four operations check `None` **before** reading length or contents and never throw to validate input; absence is represented with `Option` by language restriction, not with a sentinel such as `-1` or the string `"absent"`.
- **Propiedad y copias / Ownership and copies:** `quickSort` y `heapSort` devuelven la **misma** referencia (`===`) y el array ya ordenado; `mergeSort` y `redBlackTreeSort` devuelven una referencia distinta (`!==`) y dejan la entrada intacta incluso para vacío y singleton. `Array.to_list`/`Array.of_list` en merge y la reconstrucción del árbol en rojo-negro son copias de contenedor, suficientes porque los valores son enteros / `quickSort` and `heapSort` return the **same** reference (`===`) already sorted; `mergeSort` and `redBlackTreeSort` return a distinct reference (`!==`) and leave the input untouched, even for empty and singleton. `Array.to_list`/`Array.of_list` in merge and tree rebuilding in red-black are container copies, sufficient because values are integers.
- **Recursión y TCO / Recursion and TCO:** `quickSortRange` recurre **solo** en la partición menor e itera la mayor, por lo que la profundidad viva es `O(log n)` aun sin garantía de TCO; `mergeAcc` y `reverseOnto` son recursivos de cola y su versión con acumulador invertido es la que evita concatenaciones `O(n²)`; `insertNode` baja una rama por llamada y el LLRB limita la profundidad a `O(log d)`. Las pruebas de los 14 casos, la ausencia y las invariantes cubren su comportamiento / `quickSortRange` recurses **only** into the smaller partition and iterates the larger, so live depth is `O(log n)` even without a TCO guarantee; `mergeAcc` and `reverseOnto` are tail-recursive and their reversed-accumulator form is what avoids `O(n²)` concatenation; `insertNode` descends one branch per call and LLRB bounds depth at `O(log d)`. The 14-case, absence, and invariant tests cover their behaviour.
- **Memoria y compartición / Memory and sharing:** el heap no usa memoria auxiliar (`O(1)`), el merge usa el buffer de lista `O(n)` de la referencia y el LLRB comparte los subárboles no recorridos entre versiones, de modo que cada inserción asigna `O(log d)` nodos en lugar de copiar el árbol; `Empty` se comparte sin coste / the heap uses no auxiliary memory (`O(1)`), merge uses the reference's `O(n)` list buffer, and LLRB shares untraversed subtrees across versions, so each insertion allocates `O(log d)` nodes instead of copying the tree; `Empty` is shared at no cost.
- **Superficie de prueba / Test surface:** `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert` y `rbToSequence` son públicos porque `test/` es un módulo separado; `siftDown` valida `n` y `root` y devuelve `None` sin mutar ante límites inválidos. Las comprobaciones de invariantes (`isMaxHeap`, `suffixOk`, `inspect`, `checkTree`) viven en `test/`, no en `src/` como un booleano opaco / `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, and `rbToSequence` are public because `test/` is a separate module; `siftDown` validates `n` and `root` and returns `None` without mutating on invalid bounds. Invariant checks (`isMaxHeap`, `suffixOk`, `inspect`, `checkTree`) live in `test/`, not in `src/` as an opaque boolean.
- **Organización de las pruebas / Test organisation:** suite agregada con seis `describe` en un solo archivo; cada caso copia su fixture (`Array.copy`), no comparte estado y el runner `npm test` ejecuta todos los grupos y propaga cualquier fallo al proceso / aggregate suite with six `describe` groups in one file; each case copies its fixture (`Array.copy`), shares no state, and the `npm test` runner executes every group and propagates any failure to the process.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Option`/`Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Option`/`Maybe` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

**ES:** La lista completa, por artefacto, vive en [`WORKFLOW.md`](../../../../docs/WORKFLOW.md); estos puntos son el mínimo para el README del módulo.
**EN:** The full list, per artefact, lives in [`WORKFLOW.md`](../../../../docs/WORKFLOW.md); these points are the minimum for the module README.

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`README.md`](../../foundations/numbers/README.md) |
| Acta de evidencia / Evidence record | [`docs/evidence/algorithms/efficient_sort/rescript.md`](../../../../docs/evidence/algorithms/efficient_sort/rescript.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [https://rescript-lang.org/docs/manual/v11.0.0/overview](https://rescript-lang.org/docs/manual/v11.0.0/overview) |
