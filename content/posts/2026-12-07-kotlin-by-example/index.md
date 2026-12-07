---
title: Kotlin by Example
summary: "A quick tour of Kotlin for Java developers, mostly in code."
tags:
  - Kotlin
---

I have a secret to share. I have fallen in love with Kotlin. As someone who frequently has to code in Java, I
find Kotlin liberating. Many of its language features are things Java only gets through libraries. Some of the
most notable for me are:

- Extension functions (no more `Streamable` `.stream()` propagation everywhere)
- Better type inference
- Coroutines
- Null safety
- Mutability syntax

In any case, let's start to learn some Kotlin. Most of this post is code with a short note on what to notice.

## Variables

`var` declares a mutable variable and `val` a read-only one. Prefer `val` unless you need to reassign.

```kt
var x = 1
x = 2

val y = 1
y = 2   // Illegal, val can't be reassigned.
```

The same split applies to collections. The default collection interfaces are read-only, and you ask for a
mutable one by name.

```kt
val xs = listOf(1, 2)
xs.add(3)             // Illegal, List has no add.

val ys = mutableListOf(1, 2)
ys.add(3)             // [1, 2, 3]
```

## Basic Types

The basic types are `Byte`, `Short`, `Int`, `Long`, `Float`, `Double`, their unsigned versions (e.g. `UInt`),
`Boolean`, `Char` and `String`. See the
[standard library documentation](https://kotlinlang.org/api/latest/jvm/stdlib/kotlin/) for a full description
of each, and the
[standard library repository](https://github.com/JetBrains/kotlin/tree/f3385fbdcb8b9dc29661a8a4973c855cdcf73767/core/builtins/native/kotlin)
for their source.

On the JVM the numbers, `Boolean` and `Char` compile down to primitives (i.e. unboxed value types). They are
only boxed when nullable (e.g. `Int?`) or used as a generic type argument (e.g. `List<Int>`).

<!-- prettier-ignore-start -->
> [!NOTE]
> Unlike Java, Kotlin has a unified type system where every type inherits from
> [`Any`](https://github.com/JetBrains/kotlin/blob/f3385fbdcb8b9dc29661a8a4973c855cdcf73767/core/builtins/native/kotlin/Any.kt).
> This is much like C#'s unified type system
> ([CTS](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/types/#the-common-type-system)). The
> basic types themselves are not boxed but still sit in the same type hierarchy. Marcos Sandoval has a good
> diagram of it in
> [Kotlin Type System: Unveiling the Mystery](https://medium.com/@m.sandovalcalvo/kotlin-type-system-unveiling-the-mystery-50613f0db893).
<!-- prettier-ignore-end -->

The type is inferred from the literal, so you only need to declare it when you want something other than the
default.

```kt
var a = 1           // Infers Int
var b: Int = 1      // Not needed
var c = 1L          // Infers Long
var d: Byte = 1     // Needed here
var e: Short = 1    // Needed here
var f = true        // Infers Boolean
var g = 1.0         // Infers Double
var h = 1.0f        // Infers Float
var i = 1u          // Infers UInt
var j = 1uL         // Infers ULong
var k: Double = 1   // Illegal, no implicit widening from Int.
```

Number literals have a few other forms.

```kt
val x = 0b00001011  // Binary
val y = 0x0F        // Hex
val z = 1.0e10      // Double
val w = 1_000_000L  // Underscores are ignored and only help readability.
```

Boolean operators `||` and `&&` short-circuit like Java. The infix functions `or` and `and` always evaluate
both sides.

## Strings

```kt
val x = "escaped string\n"
val y = """
  multiline
"""
val z = "x" + 1                   // "x1", the Int is converted.
val i = 1
val t = "i = $i"                  // "i = 1"
val s = "abc"
val u = "$s.length = ${s.length}" // "abc.length = 3"
```

Notice the last one. `$s` only substitutes `s`, so you need `${}` for anything more than a name.

## Arrays

### Boxed

`Array<T>` holds references, so its numbers are boxed.

```kt
val x = arrayOf(1, 2, 3)
val y = Array(3) { i -> (i * i).toString() }  // "0", "1", "4"
```

### Unboxed

Each primitive has its own array class that compiles to a Java primitive array (e.g. `int[]`): `BooleanArray`,
`ByteArray`, `ShortArray`, `IntArray`, `LongArray`, `FloatArray`, `DoubleArray` and `CharArray`.

```kt
val x = IntArray(3) { 1 }   // 1, 1, 1
val y = intArrayOf(1, 1, 1)
val z = uintArrayOf(1u, 2u) // Unsigned versions (e.g. UIntArray) exist too.
```

## Null Safety

A type can't hold `null` unless you add `?` to it. The compiler then makes you handle the `null` case before
you use the value.

```kt
val a: String = null              // Illegal
val b: String? = null
b.length                          // Illegal, b could be null.
b?.length                         // null, the safe call skips the access.
b?.length ?: 0                    // 0, the Elvis operator gives a default.
b!!.length                        // Throws NullPointerException.
```

Use `!!` sparingly. It turns the compile-time check back into a runtime failure.

## Visibility

See the [visibility modifiers documentation](https://kotlinlang.org/docs/visibility-modifiers.html) for the
details.

```kt
val a = 1           // Public, the default.
public val b = 1
private val c = 1   // Visible inside the file (or class).
internal val d = 1  // Visible inside the same module.
protected val e = 1 // Class members only, visible to subclasses.
```

The default is public, unlike Java's package-private. Kotlin has no package-private, and `internal` is the
closest replacement.

## Functions

```kt
fun foo() {}            // Returns Unit, Kotlin's void.
fun bar(): Unit {}      // Same thing.
```

A function with a single expression can drop the braces and `return`.

```kt
fun add(x: Int, y: Int): Int = x + y
fun add2(x: Int, y: Int): Int { return x + y }
```

### Lambdas

Collection functions like [`map`](https://kotlinlang.org/api/latest/jvm/stdlib/kotlin.collections/map.html)
take a lambda as their last argument. See the
[collection transformations](https://kotlinlang.org/docs/collection-transformations.html) docs for the rest.

```kt
inline fun <R> IntArray.map(transform: (Int) -> R): List<R>
```

If you write the lambda the Java way, it doesn't compile.

```kt
intArrayOf(1, 2, 3).map(x -> x + 1) // Illegal
```

The compiler doesn't recognize this as a lambda (unlike Java). It tries to parse the first token `x` as a
non-lambda variable. We need to use `{}` to indicate we are passing a lambda function.

```kt
intArrayOf(1, 2, 3).map({ x -> x + 1 })
```

When the lambda is the last argument it can move outside the parentheses, and the parentheses can go if
nothing is left in them. A lambda with one parameter can also drop it and use `it`.

```kt
intArrayOf(1, 2, 3).map { x -> x + 1 }
intArrayOf(1, 2, 3).map { it + 1 }
```

Function references can also be passed.

```kt
fun inc(x: Int): Int = x + 1
intArrayOf(1, 2, 3).map(::inc)
```

### Extension Functions

An extension function adds a method to a type you don't own, without subclassing or a wrapper. Inside it,
`this` is the receiver.

```kt
fun String.shout(): String = uppercase() + "!"

"hi".shout()  // "HI!"
```

It is resolved statically, so it can't see private members and doesn't override anything. This is how much of
the standard library (e.g. `map` above) is written.

## Classes

```kt
class A
```

### Constructors

The primary constructor goes in the class header.

```kt
class A                     // Legal, gets a default no-argument constructor.
class B()                   // Same thing, no braces needed.
class C(val x: Int)         // Constructor parameters marked val or var are properties as well.
class D(private val x: Int)
class E(x: Int)             // Plain parameter, only visible to initializers.
```

### Properties

```kt
class A(private val x: Int) {
  private val y: Int = x + 1
}
```

### Data Classes

A data class has value semantics. Its equality is based on its properties rather than its reference (i.e. its
address in memory). This means that two instances with the same values are equal.

```kt
data class A(val x: Int, val y: String)
A(1, "a") == A(1, "a")   // true

class B(val x: Int, val y: String)
B(1, "a") == B(1, "a")   // false
```

In Kotlin `==` calls `equals`. Use `===` to compare references.

That changes if a property has reference semantics.

```kt
data class A(val x: Int, val y: B)
class B(val x: Boolean)

A(1, B(true)) == A(1, B(true))   // false
```

This is because `class B` has reference semantics, so the generated `equals` compares the two `B` references.
If we make it a `data class`, the comparison goes all the way down.

```kt
data class A(val x: Int, val y: B)
data class B(val x: Boolean)

A(1, B(true)) == A(1, B(true))   // true
```

Data classes also generate `hashCode`, `toString`, `copy` and destructuring. For more information, see the
[Kotlin documentation on data classes](https://kotlinlang.org/docs/data-classes.html).

## Generics

See the [type system specification](https://kotlinlang.org/spec/type-system.html) for the formal details.

### Type Constraints

`T : U` constrains `T` to be a subtype of `U`, like `T extends U` in Java.

```kt
fun <T : Comparable<T>> maxOf(a: T, b: T): T = if (a > b) a else b
```

A type parameter with no constraint is `T : Any?`, so it can be nullable. Use `T : Any` to rule out `null`.

### Variance

Kotlin marks variance with `out` (covariant, the type is only produced) and `in` (contravariant, the type is
only consumed). Declare it once on the class instead of with wildcards (e.g. `? extends T`) at every use.

```kt
class Box<out T>(val value: T)
class Sink<in T> {
  fun put(x: T) {}
}

val a: Box<Any> = Box<String>("s")  // Legal, a Box<String> is a Box<Any>.
val b: Sink<String> = Sink<Any>()   // Legal, a Sink<Any> takes Strings too.
```

Put another way, given `A` is a subtype of `B`:

- `Box<A>` is a subtype of `Box<B>` - `out` keeps the direction.
- `Sink<B>` is a subtype of `Sink<A>` - `in` flips it.

When a class can't be declared either way (e.g. `MutableList<T>`), use the same keywords at the use site (e.g.
`MutableList<out Number>`), much like Java's wildcards.

## Type Checks and Smart Casts

`is` checks a type, and after a successful check the compiler casts for you. See the
[type checks documentation](https://kotlinlang.org/docs/typecasts.html) for the rules.

```kt
fun describe(x: Any): String = when (x) {
  is Int -> "Int plus one is ${x + 1}"         // x is an Int here.
  is String -> "String of length ${x.length}"  // x is a String here.
  else -> "Something else"
}
```

`as` casts explicitly and throws if it fails. `as?` returns `null` instead.

```kt
val x: Any = "abc"
(x as String).length  // 3
x as? Int             // null
x as Int              // Throws ClassCastException.
```

## Style & Convention

### Class Layout

The [coding conventions](https://kotlinlang.org/docs/coding-conventions.html#class-layout) give an order for
class contents.

#### Syntax

- Property declarations and initializer blocks
- Secondary constructors
- Method declarations
- Companion object

```kt
class A(var x: Int) {
  val m: Int

  init {
    m = 2
  }

  constructor(x: Long) : this(x.toInt())

  fun calculate() = ++x * m

  companion object {
    fun parse(x: String) = A(x.toInt())
  }
}
```

#### Semantic

Within each group, keep related things together rather than sorting them.

```kt
class Calculator {
  // Group logically, not syntactically (e.g. alphabetically or by visibility).
  internal var y1: Float
  private var y2: Double

  private var x1: Int
  val x2: Long

  init {
    y1 = 1.0f
    y2 = 1.0

    x1 = 1
    x2 = 1L
  }

  // Same idea here. Put nested classes next to the code that uses them.
  private class SumX(val x1: Int, val x2: Long) {
    fun getResult(): Long = x1 + x2
  }
  fun calculateX(): Long = SumX(addOneToX1(), multiplyX2ByFour()).getResult()
  private fun addOneToX1(): Int = x1 + 1
  private fun multiplyX2ByFour(): Long = x2 * 4

  private class MultiplyY(val y1: Float, val y2: Double) {
    fun getResult(): Double = y1 * y2
  }
  fun calculateY(): Double = MultiplyY(subtractOneFromY1(), multiplyY2ByTwo()).getResult()
  private fun subtractOneFromY1(): Float = y1 - 1
  private fun multiplyY2ByTwo(): Double = y2 * 2.0

  companion object {
    fun create() = Calculator()
  }

  // Nested classes not used by the class go at the end, after the companion object.
  class LogicallyFitsHereButNotUsed
}
```

## Conclusion

To recap the main differences from Java:

- `val` and read-only collections by default.
- Null safety through `?`, `?.` and `?:`.
- Lambdas in braces, and extension functions for types you don't own.
- Data classes for value semantics.
- `out` and `in` instead of wildcards.
- Smart casts after `is`.

I left out coroutines, which deserve their own post. The
[Kotlin documentation](https://kotlinlang.org/docs/home.html) and
[Kotlin Koans](https://kotlinlang.org/docs/koans.html) are good places to keep going. I hope this saves you
some time getting started. Good luck!
