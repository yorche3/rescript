open Jest
open Expect

// Casos de prueba de la especificación 08_Efficient_Sort.md (tabla de 11 filas + notas).
//
// Mapa: operación/variante → casos → grupo lógico (describe) → este archivo → `npm test` (jest).
// - quickSort, heapSort (mutables, conservan identidad) y mergeSort, redBlackTreeSort (no alteran
//   la entrada y devuelven otro contenedor): las 11 filas de la tabla en cada uno.
// - Heap: heapBuild/siftDown (Vía A: contrato público del módulo) con invariantes en `test/`.
// - Árbol: rbEmpty/rbInsert/rbToSequence; las invariantes se leen del tipo público `rbTree`.
//
// Ausencia: `option<array<int>>`; `None` es la entrada ausente y se prueba separada de
// `Some([])`, `Some([0])` y `Some([-1])`. Los fixtures se copian en cada caso (aislamiento).

let unordered_input = [12, 11, 13, 5, 6, 7]
let unordered_output = [5, 6, 7, 11, 12, 13]
let duplicates_input = [4, 10, 3, 5, 1, 4]
let duplicates_output = [1, 3, 4, 4, 5, 10]
let all_equal_input = [5, 5, 5]
let all_equal_output = [5, 5, 5]
let ascending_input = [1, 2, 3, 4, 5]
let ascending_output = [1, 2, 3, 4, 5]
let reverse_input = [9, 8, 7, 6, 5, 4]
let reverse_output = [4, 5, 6, 7, 8, 9]
let odd_input = [3, 1, 2]
let odd_output = [1, 2, 3]
let even_input = [4, 2, 1, 3]
let even_output = [1, 2, 3, 4]
let negatives_input = [0, -5, 7, -2, 3]
let negatives_output = [-5, -2, 0, 3, 7]
let two_descending_input = [2, 1]
let two_descending_output = [1, 2]
let two_ascending_input = [1, 2]
let two_ascending_output = [1, 2]
let two_equal_input = [1, 1]
let two_equal_output = [1, 1]
let repeated_negatives_input = [-1, 0, -1]
let repeated_negatives_output = [-1, -1, 0]
let single_input = [1]
let single_output = [1]
let empty_input: array<int> = []
let empty_output: array<int> = []
let zero_input = [0]
let minus_one_input = [-1]

let cases = [
  ("an unordered sequence", unordered_input, unordered_output),
  ("a sequence with duplicates", duplicates_input, duplicates_output),
  ("all equal elements", all_equal_input, all_equal_output),
  ("an ascending sequence", ascending_input, ascending_output),
  ("a reverse-ordered sequence", reverse_input, reverse_output),
  ("an odd sized sequence", odd_input, odd_output),
  ("an even sized sequence", even_input, even_output),
  ("a sequence with negatives", negatives_input, negatives_output),
  ("two elements descending", two_descending_input, two_descending_output),
  ("two elements ascending", two_ascending_input, two_ascending_output),
  ("two equal elements", two_equal_input, two_equal_output),
  ("repeated negatives", repeated_negatives_input, repeated_negatives_output),
  ("a single element", single_input, single_output),
  ("an empty sequence", empty_input, empty_output),
]

let sortedCopy = (a: array<int>) => {
  Belt.SortArray.stableSortBy(a, (x, y) => x - y)
}

// Orden, longitud y frecuencias: la salida es la permutación ordenada de la entrada.
let isSortedPermutation = (input, output) =>
  Array.length(input) == Array.length(output) && sortedCopy(input) == output

// Ejecutor compartido: la salida es `expected` y es permutación de la entrada.
let assertSorts = (description, sorter, input, expected) =>
  test(description, () => {
    let fixture = Array.copy(input)
    switch sorter(Some(fixture)) {
    | Some(out) => expect((out, isSortedPermutation(input, out)))->toEqual((expected, true))
    | None => expect("None")->toEqual("Some")
    }
  })

// Mutables: la salida es el mismo contenedor y contiene el resultado.
let assertInPlace = (description, sorter, input) =>
  test(description, () => {
    let fixture = Array.copy(input)
    switch sorter(Some(fixture)) {
    | Some(out) => expect((out === fixture, fixture == sortedCopy(input)))->toEqual((true, true))
    | None => expect("None")->toEqual("Some")
    }
  })

// No mutables: entrada intacta y contenedor distinto (también vacío/singleton).
let assertPreserves = (description, sorter, input) =>
  test(description, () => {
    let fixture = Array.copy(input)
    switch sorter(Some(fixture)) {
    | Some(out) => expect((out !== fixture, fixture == input))->toEqual((true, true))
    | None => expect("None")->toEqual("Some")
    }
  })

let assertAbsent = (description, sorter) =>
  test(description, () => expect(sorter(None))->toEqual(None))

let assertPresentNotAbsent = (description, sorter, input) =>
  test(description, () => {
    let result = sorter(Some(Array.copy(input)))
    expect((result == None, result))->toEqual((false, Some(input)))
  })

let algorithms = [
  ("quickSort", Efficient_sort.quickSort, true),
  ("mergeSort", Efficient_sort.mergeSort, false),
  ("heapSort", Efficient_sort.heapSort, true),
  ("redBlackTreeSort", Efficient_sort.redBlackTreeSort, false),
]

Belt.Array.forEach(algorithms, ((name, sorter, inPlace)) =>
  describe(name, () => {
    Belt.Array.forEach(cases, ((case, input, expected)) =>
      assertSorts(`${name} should sort ${case}`, sorter, input, expected)
    )
    Belt.Array.forEach(cases, ((case, input, _)) =>
      if inPlace {
        assertInPlace(`${name} should keep the container identity for ${case}`, sorter, input)
      } else {
        assertPreserves(`${name} should not alter the input nor return it for ${case}`, sorter, input)
      }
    )
    assertAbsent(`${name} should return absent for an absent input`, sorter)
    assertPresentNotAbsent(`${name} should distinguish absent from an empty sequence`, sorter, empty_input)
    assertPresentNotAbsent(`${name} should distinguish absent from [0]`, sorter, zero_input)
    assertPresentNotAbsent(`${name} should distinguish absent from [-1]`, sorter, minus_one_input)
  })
)

// ---------------------------------------------------------------------------
// Heap
// ---------------------------------------------------------------------------

let isMaxHeap = (a: array<int>, n) => {
  let ok = ref(true)
  for i in 0 to n - 1 {
    let l = 2 * i + 1
    let r = 2 * i + 2
    if l < n && a[l] > a[i] {
      ok := false
    }
    if r < n && a[r] > a[i] {
      ok := false
    }
  }
  ok.contents
}

// Prefijo activo <= sufijo y sufijo ordenado.
let suffixOk = (a: array<int>, n) => {
  let len = Array.length(a)
  let ok = ref(true)
  for i in n to len - 2 {
    if a[i] > a[i + 1] {
      ok := false
    }
  }
  if n < len {
    for i in 0 to n - 1 {
      if a[i] > a[n] {
        ok := false
      }
    }
  }
  ok.contents
}

let unwrap = (o: option<array<int>>) => Belt.Option.getWithDefault(o, [])

let heap_sizes = [
  ("an even sized heap", [3, 9, 2, 1, 7, 8]),
  ("an odd sized heap", [4, 10, 3, 5, 1]),
  ("a heap where the last parent has only a left child", [1, 2, 3, 4]),
]

describe("Heap", () => {
  Belt.Array.forEach(heap_sizes, ((case, input)) => {
    test(`heapBuild should satisfy parent >= children for ${case}`, () => {
      let built = Efficient_sort.heapBuild(Some(Array.copy(input)))->unwrap
      expect((isMaxHeap(built, Array.length(input)), isSortedPermutation(input, sortedCopy(built))))
      ->toEqual((true, true))
    })
    test(`extraction should keep heap, sorted suffix and prefix <= suffix for ${case}`, () => {
      let n = Array.length(input)
      let a = ref(Efficient_sort.heapBuild(Some(Array.copy(input)))->unwrap)
      let ok = ref(true)
      for last in n - 1 downto 1 {
        let arr = a.contents
        let tmp = arr[0]
        arr[0] = arr[last]
        arr[last] = tmp
        a := Efficient_sort.siftDown(Some(arr), last, 0)->unwrap
        ok := ok.contents && isMaxHeap(a.contents, last) && suffixOk(a.contents, last)
      }
      expect((ok.contents, a.contents))->toEqual((true, sortedCopy(input)))
    })
  })
})

// ---------------------------------------------------------------------------
// Red-black tree (LLRB)
// ---------------------------------------------------------------------------

open Efficient_sort

// Devuelve (válido, altura negra, suma de contadores).
let rec inspect = (tree, lo, hi, parentRed) =>
  switch tree {
  | Empty => (true, 1, 0)
  | Node(n) =>
    let isRed = n.color == Red
    let inBounds = lo->Belt.Option.mapWithDefault(true, l => n.key > l) &&
      hi->Belt.Option.mapWithDefault(true, h => n.key < h)
    let noRedRed = !(parentRed && isRed)
    let noRightRed = switch n.right {
    | Node(r) => r.color == Black
    | Empty => true
    }
    let (lv, lh, lc) = inspect(n.left, lo, Some(n.key), isRed)
    let (rv, rh, rc) = inspect(n.right, Some(n.key), hi, isRed)
    (
      inBounds && noRedRed && noRightRed && n.count > 0 && lv && rv && lh == rh,
      lh + (isRed ? 0 : 1),
      n.count + lc + rc,
    )
  }

let checkTree = (tree, inserted) => {
  let rootBlack = switch tree {
  | Node(n) => n.color == Black
  | Empty => true
  }
  let (valid, _, total) = inspect(tree, None, None, false)
  rootBlack && valid && total == inserted
}

let tree_scenarios = [
  ("a left rotation", [1, 2]),
  ("a right rotation and colors", [3, 2, 1]),
  ("combined rotations", [3, 1, 2]),
  ("propagation", [1, 2, 3, 4, 5, 6, 7]),
  ("propagation in reverse", [7, 6, 5, 4, 3, 2, 1]),
  ("counters for duplicates", [2, 2, 1, 3, 2]),
]

describe("RedBlackTree", () => {
  test("rbEmpty should be an empty valid tree", () =>
    expect((rbToSequence(rbEmpty()), checkTree(rbEmpty(), 0)))->toEqual(([], true))
  )
  Belt.Array.forEach(tree_scenarios, ((case, values)) =>
    test(`rbInsert should keep every invariant after each insertion for ${case}`, () => {
      let tree = ref(rbEmpty())
      let oks = []
      Belt.Array.forEachWithIndex(values, (i, v) => {
        tree := rbInsert(tree.contents, v)
        Js.Array2.push(oks, checkTree(tree.contents, i + 1))->ignore
      })
      expect((oks, rbToSequence(tree.contents)))
      ->toEqual((Belt.Array.map(values, _ => true), sortedCopy(values)))
    })
  )
})
