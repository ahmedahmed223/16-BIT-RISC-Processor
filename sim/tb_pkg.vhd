----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: ahmed ahmed
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_pkg
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: shared testbench helpers
--   to_hex    : function, turns a word into a hex string for reports
--   check     : procedure, compares a value and prints pass / FAIL
--   check_mem : procedure, reads a data memory word through the viewer port
--   final_report : procedure, prints the PASSED / FAILED line at the end
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package tb_pkg is

    -- vector length has to be a multiple of 4 (4, 8, 12, 16 bits)
    function to_hex(w : STD_LOGIC_VECTOR) return string;

    procedure check(name     : in string;
                    actual   : in STD_LOGIC_VECTOR;
                    expected : in STD_LOGIC_VECTOR;
                    variable errors : inout natural);

    procedure check_mem(addr     : in natural;
                        expected : in natural;
                        signal View_Address : out STD_LOGIC_VECTOR(7 downto 0);
                        signal View_Data    : in  STD_LOGIC_VECTOR(15 downto 0);
                        variable errors : inout natural);

    procedure final_report(name : in string; errors : in natural);

end tb_pkg;


package body tb_pkg is

    function to_hex(w : STD_LOGIC_VECTOR) return string is
        constant digits : string(1 to 16) := "0123456789ABCDEF";
        variable v      : STD_LOGIC_VECTOR(w'length - 1 downto 0) := w;
        variable s      : string(1 to w'length / 4);
        variable nib    : STD_LOGIC_VECTOR(3 downto 0);
    begin
        -- s(1) is the most significant digit
        for i in s'range loop
            nib := v(w'length - 1 - 4*(i-1) downto w'length - 4*i);
            if Is_X(nib) then
                s(i) := 'X';
            else
                s(i) := digits(to_integer(unsigned(nib)) + 1);
            end if;
        end loop;
        return s;
    end function;

    procedure check(name     : in string;
                    actual   : in STD_LOGIC_VECTOR;
                    expected : in STD_LOGIC_VECTOR;
                    variable errors : inout natural) is
    begin
        if actual /= expected then
            report "FAIL " & name & ": got " & to_hex(actual) & ", expected " & to_hex(expected)
                severity error;
            errors := errors + 1;
        else
            report "pass " & name & " = " & to_hex(actual);
        end if;
    end procedure;

    procedure check_mem(addr     : in natural;
                        expected : in natural;
                        signal View_Address : out STD_LOGIC_VECTOR(7 downto 0);
                        signal View_Data    : in  STD_LOGIC_VECTOR(15 downto 0);
                        variable errors : inout natural) is
    begin
        -- point the viewer port at the address, then give the async read time to settle
        View_Address <= std_logic_vector(to_unsigned(addr, 8));
        wait for 1 ns;
        if unsigned(View_Data) /= to_unsigned(expected, 16) then
            report "FAIL mem[" & integer'image(addr) & "] = " & to_hex(View_Data)
                   & ", expected " & integer'image(expected) severity error;
            errors := errors + 1;
        else
            report "pass mem[" & integer'image(addr) & "] = "
                   & integer'image(to_integer(unsigned(View_Data))) & " (0x" & to_hex(View_Data) & ")";
        end if;
    end procedure;

    procedure final_report(name : in string; errors : in natural) is
    begin
        if errors = 0 then
            report "==== " & name & " PASSED ====";
        else
            report "==== " & name & " FAILED: " & integer'image(errors) & " error(s) ====" severity error;
        end if;
    end procedure;

end tb_pkg;
