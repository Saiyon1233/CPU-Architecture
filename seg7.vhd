library ieee;
use ieee.std_logic_1164.all;

entity seg7 is
port (bcd : in std_logic_vector(3 downto 0) ;
leds : out std_logic_vector(1 to 7) ) ;
end seg7 ;
architecture Behaviour of seg7 is
begin
	with bcd select
		  leds <= "1111110" when "0000" ,
					 "0110000" when "0001" ,
					 "1111001" when "0010" ,
					 "0110011" when "0011" ,
					 "1011011" when "0100" ,
					 "0011111" when "0101" ,
					 "1111110" when "0110" ,
					 "1110000" when "0111" ,
					 "1111111" when "1111" ,
					 "1111011" when "1001" ,
					 "-------" when others ;
end Behaviour ;