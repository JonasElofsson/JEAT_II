module Sprite(line, pixel, C_ADR, C_DATA, C_WR, P_DATA, P_WR, P_ADDRESS,  
					PIXEL_OUT, PIXEL_OUT_E, GOT_PIXEL, clk, NEW_FRAME);
					
input wire clk;
input wire NEW_FRAME;

output reg GOT_PIXEL;
always @(posedge clk)
begin
	GOT_PIXEL <= (PixelFromRAM && Visible && InArea && (WX <= pixel) && (Wx >= pixel) && (WY <= line) && (Wy >= line));
end
	
input wire PIXEL_OUT_E;

inout [7:0]PIXEL_OUT;
assign PIXEL_OUT = (PIXEL_OUT_E) ? PixelFromRAM : 8'bz;

input wire[7:0]line; //Currently drawn line
input wire[8:0]pixel; //Currently drawn pixel

input wire[3:0]C_ADR; //Config adr
input wire[7:0]C_DATA; //Config data
input wire C_WR; //Config write, active high

wire InArea;
assign InArea = (SpritePixel >= 0) && (SpritePixel <= 31) && (SpriteLine >= 0) && (SpriteLine <= 31);

reg [8:0]DisplayLine = 9'b000000000;
reg [8:0]DisplayPixel = 9'b000000000;
reg Visible = 0;

reg [8:0]WX = 9'd0;
reg [7:0]WY = 8'd0;
reg [8:0]Wx = 9'd320;
reg [7:0]Wy = 8'd240;

input wire[7:0]P_DATA; //Pixel data
input wire P_WR;
input wire[9:0]P_ADDRESS;

wire [8:0] SpriteLine; 
assign SpriteLine = line - DisplayLine;

wire [8:0] SpritePixel; 
assign SpritePixel = pixel - DisplayPixel;

wire [8:0] SpritePixel_p;
assign SpritePixel_p = SpritePixel + 1;

reg [9:0]PixelRAMADR;

always @(posedge clk)
begin
	if(!InArea)
	begin
		PixelRAMADR <= {SpriteLine[4:0], 5'b00000};
	end
	else
	begin
		PixelRAMADR <= {SpriteLine[4:0], SpritePixel[4:0]};
	end
end

//assign PixelRAMADR = {SpriteLine[4:0], SpritePixel[4:0]};
wire [7:0]PixelFromRAM;

RAM_1024B	RAM (
	.clock ( clk ),
	.data ( P_DATA ),
	.rdaddress ( PixelRAMADR ),
	.wraddress ( P_ADDRESS ),
	.wren ( P_WR),
	.q ( PixelFromRAM )
	);

reg [8:0]DisplayLine_b = 0;
reg [8:0]DisplayPixel_b = 0;
reg Visible_b = 0;

reg NewFrame = 0;
reg update_flag = 0;

always @(posedge clk)
begin

	NewFrame <= NEW_FRAME;

	if(C_WR)
	begin
		case (C_ADR)
			4'h0:
			begin
				update_flag <= 0;
				DisplayLine_b[7:0] <= C_DATA;
			end
			4'h1:
			begin
				update_flag <= 0;
				DisplayPixel_b[8] <= C_DATA[0];
				DisplayLine_b[8] <= C_DATA[1];
				Visible_b <= C_DATA[7];
			end
			4'h2:
			begin
				update_flag <= 1;
				DisplayPixel_b[7:0] <= C_DATA;
			end
			4'h8:
				WX[7:0] <= C_DATA;
			4'h9:
				WX[8] <= C_DATA[0];
			4'hA:
				WY <= C_DATA;
			4'hB:
				Wx[7:0] <= C_DATA;
			4'hC:
				Wx[8] <= C_DATA[0];
			4'hD:
				Wy <= C_DATA;
		endcase
	end
	
	if((NewFrame != NEW_FRAME) && update_flag)
	begin
		Visible <= Visible_b;
		DisplayLine <= DisplayLine_b;
		DisplayPixel <= DisplayPixel_b;
	end
	
end
	
endmodule

