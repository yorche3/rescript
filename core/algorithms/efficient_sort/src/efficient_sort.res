// efficient_sort — ordenamientos eficientes (módulo 08).
//
// Especificación: 08_Efficient_Sort
//
// Contrato: recibe `option<array<int>>`; `None` es la entrada ausente y
// devuelve `None`, mientras que `Some([])` es una secuencia presente que
// devuelve una secuencia presente vacía. No se lanzan excepciones para validar
// la entrada.
//
// Propiedad: quickSort y heapSort ordenan in-place sobre el array recibido y
// devuelven ese mismo contenedor (misma referencia). mergeSort y
// redBlackTreeSort devuelven un contenedor nuevo y no tocan la entrada, incluso
// con cero o un elemento.
//
// Adaptación de familia (F5, V2 funcional): el árbol rojo-negro es un LLRB 2-3
// persistente con nodos inmutables (`rbTree`/`rbNode`); mergeSort usa la fusión
// por cabezas sobre listas con acumulador invertido. quickSort y heapSort usan
// el array mutable que exige el contrato del módulo: quick es Hoare con pivote
// central y el heap es un max-heap plano con `siftDown` iterativo.
//
// Costes: quick O(n log n) promedio y O(n²) peor, con pila O(log n) al recurrir
// solo la partición menor; merge O(n log n) en todos los casos, estable y con
// buffer auxiliar O(n); heap O(n log n) con construcción bottom-up O(n); LLRB
// con contador O(log(d + 1)) por inserción y emisión in-order Θ(n).

type color = Red | Black

type rec rbTree =
  | Empty
  | Node(rbNode)
and rbNode = {
  key: int,
  count: int,
  color: color,
  left: rbTree,
  right: rbTree,
}

// ===== Quick Sort: Hoare con pivote central =====

// Partición de Hoare 0-based. Devuelve la frontera j con low <= j < high.
let quickPartition = (arr: array<int>, low: int, high: int): int => {
  let pivot = arr[low + (high - low) / 2]
  let i = ref(low)
  let j = ref(high)
  let stop = ref(false)
  while !(stop.contents) {
    while i.contents < high && arr[i.contents] < pivot {
      i := i.contents + 1
    }
    while j.contents > low && arr[j.contents] > pivot {
      j := j.contents - 1
    }
    if i.contents >= j.contents {
      stop := true
    } else {
      let tmp = arr[i.contents]
      arr[i.contents] = arr[j.contents]
      arr[j.contents] = tmp
      i := i.contents + 1
      j := j.contents - 1
    }
  }
  j.contents
}

// Recurre solo la partición menor e itera la mayor: pila O(log n).
let rec quickSortRange = (arr: array<int>, low: int, high: int) => {
  let lo = ref(low)
  let hi = ref(high)
  while lo.contents < hi.contents {
    let p = quickPartition(arr, lo.contents, hi.contents)
    if p - lo.contents < hi.contents - p - 1 {
      quickSortRange(arr, lo.contents, p)
      lo := p + 1
    } else {
      quickSortRange(arr, p + 1, hi.contents)
      hi := p
    }
  }
}

let quickSort = (arr: option<array<int>>): option<array<int>> =>
  switch arr {
  | None => None
  | Some(a) =>
    if Array.length(a) > 1 {
      quickSortRange(a, 0, Array.length(a) - 1)
    }
    Some(a)
  }

// ===== Merge Sort: división a la mitad y fusión por cabezas =====

// Vuelca el acumulador invertido sobre el resto pendiente.
let rec reverseOnto = (pending: list<int>, tail: list<int>): list<int> =>
  switch pending {
  | list{} => tail
  | list{x, ...rest} => reverseOnto(rest, list{x, ...tail})
  }

// Fusiona dos listas ordenadas; en igualdad gana la izquierda (estable).
let rec mergeAcc = (left: list<int>, right: list<int>, reversed: list<int>): list<int> =>
  switch (left, right) {
  | (list{}, _) => reverseOnto(reversed, right)
  | (_, list{}) => reverseOnto(reversed, left)
  | (list{x, ...xs}, list{y, ...ys}) =>
    if x <= y {
      mergeAcc(xs, right, list{x, ...reversed})
    } else {
      mergeAcc(left, ys, list{y, ...reversed})
    }
  }

// Parte la lista en dos mitades en un solo recorrido lineal.
let splitAtHalf = (items: list<int>): (list<int>, list<int>) => {
  let mid = List.length(items) / 2
  let rec loop = (index: int, rest: list<int>, first: list<int>) =>
    if index == mid {
      (List.rev(first), rest)
    } else {
      switch rest {
      | list{} => (List.rev(first), list{})
      | list{x, ...xs} => loop(index + 1, xs, list{x, ...first})
      }
    }
  loop(0, items, list{})
}

let rec mergeSortList = (items: list<int>): list<int> =>
  switch items {
  | list{} => items
  | list{_} => items
  | _ =>
    let (left, right) = splitAtHalf(items)
    mergeAcc(mergeSortList(left), mergeSortList(right), list{})
  }

let mergeSort = (arr: option<array<int>>): option<array<int>> =>
  switch arr {
  | None => None
  | Some(a) => Some(Array.of_list(mergeSortList(Array.to_list(a))))
  }

// ===== Heap Sort: max-heap plano sobre el array recibido =====

let swapInPlace = (a: array<int>, i: int, j: int) => {
  let tmp = a[i]
  a[i] = a[j]
  a[j] = tmp
}

// Descenso iterativo in-place sobre el prefijo [0, n) con raíz 0-based. Con
// límites inválidos (0 <= root < n <= longitud) devuelve None (ausente).
let siftDown = (arr: option<array<int>>, n: int, root: int): option<array<int>> =>
  switch arr {
  | None => None
  | Some(a) =>
    let len = Array.length(a)
    if n < 1 || n > len || root < 0 || root >= n {
      None
    } else {
      let half = n / 2
      let current = ref(root)
      let stop = ref(false)
      while !(stop.contents) {
        if current.contents >= half {
          stop := true
        } else {
          let left = 2 * current.contents + 1
          let right = left + 1
          let largest = ref(current.contents)
          if a[left] > a[largest.contents] {
            largest := left
          }
          if right < n && a[right] > a[largest.contents] {
            largest := right
          }
          if largest.contents == current.contents {
            stop := true
          } else {
            swapInPlace(a, current.contents, largest.contents)
            current := largest.contents
          }
        }
      }
      Some(a)
    }
  }

// Construcción bottom-up en O(n) sobre el array recibido.
let heapBuild = (arr: option<array<int>>): option<array<int>> =>
  switch arr {
  | None => None
  | Some(a) =>
    let n = Array.length(a)
    if n > 1 {
      let i = ref(n / 2 - 1)
      while i.contents >= 0 {
        siftDown(Some(a), n, i.contents)->ignore
        i := i.contents - 1
      }
    }
    Some(a)
  }

let heapSort = (arr: option<array<int>>): option<array<int>> =>
  switch arr {
  | None => None
  | Some(a) =>
    let n = Array.length(a)
    if n > 1 {
      heapBuild(Some(a))->ignore
      let last = ref(n - 1)
      while last.contents > 0 {
        swapInPlace(a, 0, last.contents)
        siftDown(Some(a), last.contents, 0)->ignore
        last := last.contents - 1
      }
    }
    Some(a)
  }

// ===== Red-Black Tree Sort: LLRB 2-3 persistente con contador =====

// NIL es una hoja conceptual negra: isRed sobre Empty es false.
let isRed = (tree: rbTree): bool =>
  switch tree {
  | Empty => false
  | Node(n) => n.color == Red
  }

let leftOf = (tree: rbTree): rbTree =>
  switch tree {
  | Empty => Empty
  | Node(n) => n.left
  }

let rightOf = (tree: rbTree): rbTree =>
  switch tree {
  | Empty => Empty
  | Node(n) => n.right
  }

let opposite = (color: color): color =>
  switch color {
  | Red => Black
  | Black => Red
  }

let recolor = (n: rbNode, color: color): rbNode => {
  key: n.key,
  count: n.count,
  color,
  left: n.left,
  right: n.right,
}

let recolorTree = (tree: rbTree, color: color): rbTree =>
  switch tree {
  | Empty => Empty
  | Node(n) => Node(recolor(n, color))
  }

// Rotación izquierda persistente: transfiere el color del enlace y reutiliza
// los subárboles sin copiar sus valores.
let rotateLeft = (tree: rbTree): rbTree =>
  switch tree {
  | Empty => Empty
  | Node(n) =>
    switch n.right {
    | Empty => tree
    | Node(child) =>
      let inner = {key: n.key, count: n.count, color: Red, left: n.left, right: child.left}
      Node(
        {
          key: child.key,
          count: child.count,
          color: n.color,
          left: Node(inner),
          right: child.right,
        },
      )
    }
  }

// Rotación derecha persistente: misma transferencia del color del enlace.
let rotateRight = (tree: rbTree): rbTree =>
  switch tree {
  | Empty => Empty
  | Node(n) =>
    switch n.left {
    | Empty => tree
    | Node(child) =>
      let inner = {key: n.key, count: n.count, color: Red, left: child.right, right: n.right}
      Node(
        {
          key: child.key,
          count: child.count,
          color: n.color,
          left: child.left,
          right: Node(inner),
        },
      )
    }
  }

// Invierte el color del nodo y de sus dos hijos rojos.
let flipColors = (tree: rbTree): rbTree =>
  switch tree {
  | Empty => Empty
  | Node(n) =>
    switch (n.left, n.right) {
    | (Node(l), Node(r)) =>
      Node(
        {
          key: n.key,
          count: n.count,
          color: opposite(n.color),
          left: Node(recolor(l, opposite(l.color))),
          right: Node(recolor(r, opposite(r.color))),
        },
      )
    | _ => tree
    }
  }

// Inserción LLRB de referencia (2-3): reconstruye el camino y aplica las tres
// reparaciones en orden (rotar izquierda, rotar derecha, invertir colores).
// Puede devolver una raíz roja.
let rec insertNode = (tree: rbTree, value: int): rbTree => {
  let h =
    switch tree {
    | Empty => Node({key: value, count: 1, color: Red, left: Empty, right: Empty})
    | Node(n) =>
      if value < n.key {
        Node(
          {
            key: n.key,
            count: n.count,
            color: n.color,
            left: insertNode(n.left, value),
            right: n.right,
          },
        )
      } else if value > n.key {
        Node(
          {
            key: n.key,
            count: n.count,
            color: n.color,
            left: n.left,
            right: insertNode(n.right, value),
          },
        )
      } else {
        Node(
          {key: n.key, count: n.count + 1, color: n.color, left: n.left, right: n.right},
        )
      }
    }
  let afterLeft = isRed(rightOf(h)) && !isRed(leftOf(h)) ? rotateLeft(h) : h
  let afterRight =
    isRed(leftOf(afterLeft)) && isRed(leftOf(leftOf(afterLeft)))
      ? rotateRight(afterLeft)
      : afterLeft
  isRed(leftOf(afterRight)) && isRed(rightOf(afterRight))
    ? flipColors(afterRight)
    : afterRight
}

// Inserción completa: repara y pinta de negro la raíz devuelta.
let rbInsert = (tree: rbTree, value: int): rbTree =>
  switch insertNode(tree, value) {
  | Empty => Empty
  | Node(n) => Node(recolor(n, Black))
  }

let rbEmpty = (): rbTree => Empty

// Emisión in-order en Θ(n): se recorre derecha -> nodo -> izquierda y se
// antepone, así que la lista resultante ya sale ascendente.
let rec prependCopies = (times: int, value: int, acc: list<int>): list<int> =>
  if times <= 0 {
    acc
  } else {
    prependCopies(times - 1, value, list{value, ...acc})
  }

let rec rbEmit = (tree: rbTree, acc: list<int>): list<int> =>
  switch tree {
  | Empty => acc
  | Node(n) =>
    let withRight = rbEmit(n.right, acc)
    let withSelf = prependCopies(n.count, n.key, withRight)
    rbEmit(n.left, withSelf)
  }

let rbToSequence = (tree: rbTree): array<int> => Array.of_list(rbEmit(tree, list{}))

let redBlackTreeSort = (arr: option<array<int>>): option<array<int>> =>
  switch arr {
  | None => None
  | Some(a) =>
    let tree = ref(Empty)
    Belt.Array.forEach(a, value => {
      tree := rbInsert(tree.contents, value)
    })
    Some(rbToSequence(tree.contents))
  }
