import std;
import ${NameLower}.core;

int main()
{
    const int sum = ${Name}Core::Add(20, 22);
    if (sum != 42)
    {
        std::println(std::cerr, "[FAIL] Expected 42, got {}", sum);
        return 1;
    }
    std::println("${NameLower}_core_tests: ALL PASSED");
    return 0;
}
