// Integration checks for the 0.6.2 frontend and bundled C++ libraries.
#include <ftl/compress.h>
#include <ftl/json.h>

struct item {
    int value;
    item(int n) : value(n) {}
    item(const item& other) : value(other.value) {}
    template<class T> item(T) : value(-1) {}
};

struct reading { int id; std::string name; };
struct box { static constexpr int* ptr = nullptr; };

int main() {
    item a(17);
    item b({a});
    if (b.value != 17) return 1;
    box holder{};
    int* p(decltype(holder)::ptr);
    if (p) return 2;
    auto r = ftl::json::read<reading>(R"({"name":"vector","id":23})");
    if (!r || r->id != 23 || r->name != "vector") return 3;
    auto text = ftl::json::write(*r);
    auto restored = ftl::compress::gunzip(ftl::compress::gzip(text));
    if (!restored || *restored != text) return 4;
    auto z = ftl::compress::unzstd(ftl::compress::zstd(text));
    if (!z || *z != text) return 5;
    return 0;
}
