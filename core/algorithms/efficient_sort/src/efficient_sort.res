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

let quickSort = (_arr: option<array<int>>): option<array<int>> => None

let mergeSort = (_arr: option<array<int>>): option<array<int>> => None

let heapSort = (_arr: option<array<int>>): option<array<int>> => None

let redBlackTreeSort = (_arr: option<array<int>>): option<array<int>> => None

let heapBuild = (_arr: option<array<int>>): option<array<int>> => None

let siftDown = (_arr: option<array<int>>, _n: int, _root: int): option<array<int>> => None

let rbEmpty = (): rbTree => Empty

let rbInsert = (_tree: rbTree, _value: int): rbTree => Empty

let rbToSequence = (_tree: rbTree): array<int> => []
