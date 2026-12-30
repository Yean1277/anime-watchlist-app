abstract interface class Store {
  Future<String?> read();
  Future<void> write(String value);
}
