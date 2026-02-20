/// ═══════════════════════════════════════════════
/// Top-level ফাংশনসমূহ (Isolate এ পাঠানোর জন্য)
/// compute() ও Isolate.spawn() এর জন্য
/// top-level অথবা static function লাগবেই
/// ═══════════════════════════════════════════════

import 'dart:math';

/// ভারী কাজ: N পর্যন্ত সব প্রাইম নম্বর গোনা
/// এটি CPU-bound কাজ — Main Thread এ করলে UI ল্যাগ করবে
int countPrimesSync(int limit) {
  int count = 0;
  for (int i = 2; i <= limit; i++) {
    if (_isPrime(i)) count++;
  }
  return count;
}

bool _isPrime(int n) {
  if (n < 2) return false;
  for (int i = 2; i * i <= n; i++) {
    if (n % i == 0) return false;
  }
  return true;
}

/// compute() এর জন্য wrapper
int computePrimes(int limit) => countPrimesSync(limit);

/// Fibonacci (recursive — CPU intensive)
int fibonacciSync(int n) {
  if (n <= 1) return n;
  return fibonacciSync(n - 1) + fibonacciSync(n - 2);
}

int computeFibonacci(int n) => fibonacciSync(n);

/// প্রাইম লিস্ট তৈরি (Isolate থেকে progress সহ পাঠানোর জন্য)
List<int> findPrimesInRange(int limit) {
  final primes = <int>[];
  for (int i = 2; i <= limit; i++) {
    if (_isPrime(i)) primes.add(i);
  }
  return primes;
}

/// র‍্যান্ডম ডেটা জেনারেট (Stream ডেমোর জন্য)
double generateStockPrice(double lastPrice) {
  final random = Random();
  final change = (random.nextDouble() - 0.48) * 5;
  return (lastPrice + change).clamp(50.0, 250.0);
}