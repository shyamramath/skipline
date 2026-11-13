package com.java;

public class SwapVariableWithoutIntermediate {

    /**
     *
     * @param args
     */
    public static void main(String[] args) {
        int a =10;
        int b =20;
        System.out.println(String.format("A = %d", a));
        System.out.println(String.format("B = %d", b));

        a =  a+b;
        b =  a-b;
        a =  a-b;

        System.out.println(String.format("A = %d", a));
        System.out.println(String.format("B = %d", b));

    }

}
