package com.java;

import java.util.ArrayList;
import java.util.List;

public class Practice {


    public static void main(String[] args) {

        /*
    Given an array of integers sorted in ascending order and a target value,
    return the indexes of any pair of numbers in the array that sum to the target.
    The order of the indexes in the result doesn't matter. If no pair is found, return an empty array.
            Input: nums = [-5, -2, 3, 4, 6], target = 7
            Output: [2, 3]
    */


        Integer target = 7;
        Integer[] arr = new Integer[]{-5, -2, 3, 4, 6,1};

        int[] result = new int[0];

        outer:
        for (int i = 0; i < arr.length; i++) {
            for (int j = i + 1; j < arr.length; j++) {
                Integer sum = arr[i] + arr[j];

                if (sum.equals(target)) {
                    result = new int[]{i, j};
                    break outer;
                }
            }
        }

        System.out.println(java.util.Arrays.toString(result));

    }

}
