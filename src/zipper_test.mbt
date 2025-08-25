///|
test "zipper move_to_start and move_to_end" {
  let list = MList::from_array([1, 2, 3, 4])
  let zipper = Zipper::from_list(list).unwrap().move_right().unwrap().move_right().unwrap() // focus on 3
  let at_start = zipper.move_to_start()
  assert_eq(at_start.current(), 1)
  let at_end = at_start.move_to_end()
  assert_eq(at_end.current(), 4)
  // move_to_end from middle
  let from_middle = zipper.move_to_end()
  assert_eq(from_middle.current(), 4)
  // move_to_start from end
  let from_end = at_end.move_to_start()
  assert_eq(from_end.current(), 1)
}
///|
test "zipper creation and conversion" {
  let list = MList::from_array([1, 2, 3])
  let maybe_zipper = Zipper::from_list(list)

  // Check successful creation
  let zipper = maybe_zipper.unwrap()
  inspect(zipper, content="{left: Nil, focus: 1, right: Cons(2, Cons(3, Nil))}")

  // Check round trip
  assert_eq(zipper.to_list(), list)

  // Check creation from empty list
  let empty_list : MList[Int] = Nil
  assert_eq(Zipper::from_list(empty_list), None)
}

///|
test "zipper movement" {
  let list = MList::from_array([10, 20, 30])
  let zipper = Zipper::from_list(list).unwrap()
  assert_eq(zipper.current(), 10)

  // Move right
  let zipper_r1 = zipper.move_right().unwrap()
  assert_eq(zipper_r1.current(), 20)
  inspect(
    zipper_r1,
    content="{left: Cons(10, Nil), focus: 20, right: Cons(30, Nil)}",
  )

  // Move right again
  let zipper_r2 = zipper_r1.move_right().unwrap()
  assert_eq(zipper_r2.current(), 30)

  // Cannot move further right
  assert_eq(zipper_r2.move_right(), None)

  // Move left
  let zipper_l1 = zipper_r2.move_left().unwrap()
  assert_eq(zipper_l1.current(), 20)

  // Move left again
  let zipper_l2 = zipper_l1.move_left().unwrap()
  assert_eq(zipper_l2.current(), 10)

  // Cannot move further left
  assert_eq(zipper_l2.move_left(), None)
}

///|
test "zipper modifications" {
  let list = MList::from_array(["a", "b", "c"])
  let zipper = Zipper::from_list(list).unwrap() // focus on "a"

  // Update
  let updated_zipper = zipper.update("x")
  assert_eq(updated_zipper.current(), "x")
  assert_eq(updated_zipper.to_list(), MList::from_array(["x", "b", "c"]))

  // Insert left
  let inserted_left = zipper.insert_left("y")
  assert_eq(inserted_left.current(), "a")
  assert_eq(inserted_left.to_list(), MList::from_array(["y", "a", "b", "c"]))

  // Insert right
  let inserted_right = zipper.insert_right("z")
  assert_eq(inserted_right.current(), "a")
  assert_eq(inserted_right.to_list(), MList::from_array(["a", "z", "b", "c"]))
}

///|
test "zipper deletion" {
  let list = MList::from_array([1, 2, 3, 4])
  let zipper = Zipper::from_list(list).unwrap().move_right().unwrap() // focus on 2

  // Delete 2, focus should move to 3
  let zipper_del_middle = zipper.delete().unwrap()
  assert_eq(zipper_del_middle.current(), 3)
  assert_eq(zipper_del_middle.to_list(), MList::from_array([1, 3, 4]))

  // Delete from the end
  let zipper_at_end = Zipper::from_list(MList::from_array([1, 2]))
    .unwrap()
    .move_right()
    .unwrap() // focus on 2
  let zipper_del_end = zipper_at_end.delete().unwrap()
  assert_eq(zipper_del_end.current(), 1) // focus moves left
  assert_eq(zipper_del_end.to_list(), MList::from_array([1]))

  // Delete the only element
  let single_element_zipper = Zipper::from_list(MList::from_array([42])).unwrap()
  assert_eq(single_element_zipper.delete(), None) // results in an empty list
}
