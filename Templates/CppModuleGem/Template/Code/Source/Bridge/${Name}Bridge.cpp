#include "Bridge/${Name}Bridge.h"

import ${NameLower}.core;

namespace ${Name}::Bridge
{
    int Add(int a, int b) noexcept
    {
        try
        {
            return ${Name}Core::Add(a, b);
        }
        catch (...)
        {
            return 0;
        }
    }
}
