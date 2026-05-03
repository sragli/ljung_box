defmodule LjungBoxTest do
  use ExUnit.Case
  doctest LjungBox

  # Reference values verified by hand and against R's Box.test()
  # with type = "Ljung-Box".

  describe "autocorrelation/2" do
    test "lag 0 returns 1.0" do
      assert LjungBox.autocorrelation([1.0, 2.0, 3.0, 4.0, 5.0], 0) == 1.0
    end

    test "constant series returns 0.0 for any positive lag" do
      assert LjungBox.autocorrelation([3.0, 3.0, 3.0, 3.0, 3.0], 1) == 0.0
      assert LjungBox.autocorrelation([3.0, 3.0, 3.0, 3.0, 3.0], 2) == 0.0
    end

    test "lag-1 autocorrelation for [1, 2, 3, 4] equals 0.25" do
      # mean=2.5, variance=1.25, covariance_1=0.3125  =>  rho=0.25
      assert_in_delta LjungBox.autocorrelation([1, 2, 3, 4], 1), 0.25, 1.0e-10
    end

    test "lag-2 autocorrelation for [1, 2, 3, 4] equals -0.3" do
      # covariance_2 = -0.375  =>  rho = -0.375 / 1.25 = -0.3
      assert_in_delta LjungBox.autocorrelation([1, 2, 3, 4], 2), -0.3, 1.0e-10
    end

    test "alternating series has strong negative lag-1 autocorrelation" do
      series = List.duplicate([1.0, -1.0], 10) |> List.flatten()
      assert LjungBox.autocorrelation(series, 1) < -0.9
    end
  end

  describe "autocorrelations/2" do
    test "returns a list of exactly max_lag values" do
      assert length(LjungBox.autocorrelations([1, 2, 3, 4, 5, 6], 4)) == 4
    end

    test "first element equals autocorrelation at lag 1" do
      series = [1, 2, 3, 4, 5]
      [rho1 | _] = LjungBox.autocorrelations(series, 3)
      assert_in_delta rho1, LjungBox.autocorrelation(series, 1), 1.0e-15
    end
  end

  describe "statistic/2" do
    test "Q statistic for [1, 2, 3, 4] with 2 lags equals 1.58" do
      # Q = 4 * 6 * (0.25² / 3  +  0.09 / 2) = 24 * (1/48 + 9/200) = 1.58
      assert_in_delta LjungBox.statistic([1, 2, 3, 4], 2), 1.58, 1.0e-10
    end

    test "Q statistic is non-negative" do
      series = [3, 1, 4, 1, 5, 9, 2, 6, 5, 3]
      assert LjungBox.statistic(series, 3) >= 0.0
    end

    test "Q statistic is 0.0 for a constant series" do
      assert LjungBox.statistic([7.0, 7.0, 7.0, 7.0, 7.0], 2) == 0.0
    end
  end

  describe "test/2" do
    test "returns a map with all expected keys" do
      result = LjungBox.test(Enum.to_list(1..20), 5)
      assert Map.has_key?(result, :statistic)
      assert Map.has_key?(result, :p_value)
      assert Map.has_key?(result, :lags)
      assert Map.has_key?(result, :n)
    end

    test ":n equals the length of the input series" do
      assert LjungBox.test(Enum.to_list(1..15), 4).n == 15
    end

    test ":lags echoes the requested lag count" do
      assert LjungBox.test(Enum.to_list(1..15), 6).lags == 6
    end

    test "p-value is in [0, 1]" do
      result = LjungBox.test(Enum.to_list(1..20), 5)
      assert result.p_value >= 0.0
      assert result.p_value <= 1.0
    end

    test "statistic matches standalone statistic/2" do
      series = [1, 4, 2, 8, 5, 7, 3, 6, 9, 2, 4]
      assert LjungBox.test(series, 3).statistic == LjungBox.statistic(series, 3)
    end

    test "strongly autocorrelated series yields p-value < 0.05" do
      # Perfectly alternating series has rho_1 ≈ -1 → very large Q
      series = List.duplicate([1.0, -1.0], 25) |> List.flatten()
      assert LjungBox.test(series, 5).p_value < 0.05
    end

    test "default lags is 10" do
      series = Enum.to_list(1..50)
      assert LjungBox.test(series).lags == 10
    end

    test "raises ArgumentError when lags >= series length" do
      assert_raise ArgumentError, fn -> LjungBox.test([1, 2, 3], 5) end
    end

    test "chi-squared CDF with 2 df satisfies p-value = exp(-Q/2)" do
      # For chi-squared(df=2): CDF(x) = 1 - exp(-x/2), so p-value = exp(-Q/2).
      # Use a series with a known Q to verify the numeric CDF implementation.
      series = Enum.to_list(1..30)
      result = LjungBox.test(series, 2)
      expected_p = :math.exp(-result.statistic / 2)
      assert_in_delta result.p_value, expected_p, 1.0e-8
    end
  end
end

