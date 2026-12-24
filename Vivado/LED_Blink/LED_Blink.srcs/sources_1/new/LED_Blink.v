`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: AURA
// Engineer: Alexander Armitage
// 
// Create Date: 12/24/2026 06:53:43 PM
// Design Name: LED_Blink
// Module Name: LED_Blink
// Project Name: LED_Blink
// Target Devices: AURA FPGA
// Tool Versions: 2026.1
// Description: A simple demo script for an LED blink.
// 
// Dependencies: N/A
// 
// Revision: v1.0.0
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module LED_Blink(
    input CLK,
    input nRESET,
    output [1:0] LED
    );

    // Create registers
    reg [26:0] counter = 0;
    reg LED_state = 0;
 
    // Blink the LED once per second
    always @(posedge CLK or negedge nRESET) begin
        if (!nRESET) begin
            counter <= 0;
            LED_state <= 0;
        end else begin
            if (counter == 27'd499999999) begin
                LED_state <= !LED_state;
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end
    end
    
    // Assign IO_1 to always be on and IO_2 to blink
    assign LED = {1'b1, LED_state};

endmodule
