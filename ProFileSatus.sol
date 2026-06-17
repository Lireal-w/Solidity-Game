// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

contract PrizeDraw {
    // 二项式分布概率公式: C(n, k) * p^k * (1-p)^(n-k)
    function binomialDistribution(uint n) public pure returns (uint) {
        uint k = 1;
        uint p = 10; // 10% 的概率
        uint accuracy = 2; // 精度
        uint m = 10 ** accuracy; // 倍率
        p = p * m / 100;
        // return (1 / 10 ** k) * ((1 - 0.1) ** (n - k)) * combination(n, k);
        return combination(n, k) * (p**k) * ((m-p) ** (n-k)) / m**(n-1);
    }
    
    function combination(uint n, uint k) public pure returns (uint) {
        if (k > n) return 0;
        else if (k == 0 || k == n) return 1;
        return combination(n - 1, k - 1) + combination(n - 1, k);
    }
}
    