module TestScreen(clk, VideoActive, line, pixel, R, G, B, NumberOfpixels, pixelclk, SPI_A, SPI_D, SPI_W, RAM_D, RAM_A, RAM_CS, RAM_OE, RAM_WR, TestActive, probe, frameclk);

input wire frameclk;
output reg probe = 0;
input wire clk;
input wire VideoActive;
input wire[8:0] line;
input wire[9:0] pixel;
output reg[7:0] R;
output reg[7:0] G;
output reg[7:0] B;
input wire pixelclk;

input wire[19:0] SPI_A;
input wire[7:0] SPI_D;
input wire SPI_W;

reg frameclk_c = 0;
reg [7:0]RAM_D_out = 8'h00;
reg RAM_D_dir = 1;
inout [7:0]RAM_D;
assign  RAM_D = (RAM_D_dir) ? 8'bz : RAM_D_out;

output reg[18:0] RAM_A = 0;
output reg RAM_CS = 0;
output reg RAM_OE = 0;
output reg RAM_WR = 1;

output reg[9:0] NumberOfpixels = 10'd352;

input wire TestActive;

reg SPI_GOT_DATA = 0;
reg [2:0]RGB_NEEDS_DATA = 3'b000;
reg[7:0] Bufferedpixel = 8'h00;

reg[7:0] State = 8'h00;

reg[8:0] L1_X_OFFSET = 9'b000000000;
reg[7:0] L1_Y_OFFSET = 8'b00000000;
reg[8:0] L2_X_OFFSET = 9'b000000000;
reg[7:0] L2_Y_OFFSET = 8'b00000000;
reg[8:0] L3_X_OFFSET = 9'b000000000;
reg[7:0] L3_Y_OFFSET = 8'b00000000;

reg L1_ACTIVE = 1;
reg L2_ACTIVE = 1;
reg L3_ACTIVE = 1;

reg [7:0]BG_COLOR = 8'h10;

reg [3:0]SpriteConfigAdr = 4'h0;
reg [7:0]SpriteConfigData = 8'h00;

wire [18:0]PixelWantedAddress;
wire PixelDataWanted;
wire [7:0]SpritePixel;
wire [7:0]P_Databus_ts;
assign P_Databus_ts = RAM_D;

reg [31:0]SpriteConfigWR = 0;
reg [31:0]PixelWrite = 0;
reg [31:0]PixelWantedAddress_E = 0;
wire [31:0]P_WANTED;
reg [31:0]PixelOut_E = 0;
wire [31:0]GotPixel;

reg [7:0]SpriteShape[29:0];
reg [14:0]SpritePixelCounter = 15'b111111111111111;
wire [14:0]SpritePixelCounter_1;
wire [14:0]SpritePixelCounter_2;
assign SpritePixelCounter_1 = SpritePixelCounter - 1;
assign SpritePixelCounter_2 = SpritePixelCounter - 2;

wire [19:0]SpritePixelAddress;
assign SpritePixelAddress = {2'b00, SpriteShape[SpritePixelCounter[14:10]], SpritePixelCounter[9:0]};
reg [9:0]SpriteWriteAddress = 0;


Sprite(line, pixel, C_ADR, C_DATA, C_WR, P_DATA, P_WR, P_ADDRESS,  
					PIXEL_OUT, PIXEL_OUT_E, GOT_PIXEL, clk, NEW_FRAME);

Sprite Sprite_0(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[0]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[0]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[0]), .GOT_PIXEL(GotPixel[0]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_1(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[1]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[1]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[1]), .GOT_PIXEL(GotPixel[1]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_2(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[2]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[2]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[2]), .GOT_PIXEL(GotPixel[2]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_3(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[3]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[3]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[3]), .GOT_PIXEL(GotPixel[3]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_4(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[4]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[4]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[4]), .GOT_PIXEL(GotPixel[4]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_5(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[5]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[5]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[5]), .GOT_PIXEL(GotPixel[5]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_6(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[6]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[6]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[6]), .GOT_PIXEL(GotPixel[6]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_7(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[7]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[7]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[7]), .GOT_PIXEL(GotPixel[7]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_8(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[8]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[8]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[8]), .GOT_PIXEL(GotPixel[8]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_9(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[9]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[9]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[9]), .GOT_PIXEL(GotPixel[9]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_10(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[10]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[10]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[10]), .GOT_PIXEL(GotPixel[10]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_11(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[11]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[11]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[11]), .GOT_PIXEL(GotPixel[11]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_12(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[12]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[12]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[12]), .GOT_PIXEL(GotPixel[12]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_13(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[13]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[13]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[13]), .GOT_PIXEL(GotPixel[13]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_14(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[14]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[14]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[14]), .GOT_PIXEL(GotPixel[14]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_15(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[15]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[15]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[15]), .GOT_PIXEL(GotPixel[15]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_16(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[16]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[16]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[16]), .GOT_PIXEL(GotPixel[16]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_17(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[17]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[17]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[17]), .GOT_PIXEL(GotPixel[17]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_18(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[18]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[18]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[18]), .GOT_PIXEL(GotPixel[18]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_19(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[19]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[19]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[19]), .GOT_PIXEL(GotPixel[19]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_20(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[20]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[20]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[20]), .GOT_PIXEL(GotPixel[20]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_21(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[21]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[21]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[21]), .GOT_PIXEL(GotPixel[21]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_22(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[22]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[22]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[22]), .GOT_PIXEL(GotPixel[22]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_23(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[23]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[23]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[23]), .GOT_PIXEL(GotPixel[23]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_24(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[24]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[24]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[24]), .GOT_PIXEL(GotPixel[24]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_25(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[25]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[25]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[25]), .GOT_PIXEL(GotPixel[25]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_26(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[26]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[26]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[26]), .GOT_PIXEL(GotPixel[26]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_27(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[27]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[27]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[27]), .GOT_PIXEL(GotPixel[27]), 
					.clk(clk), .NEW_FRAME(frameclk));

Sprite Sprite_28(.line(line), .pixel(pixel), .C_ADR(SpriteConfigAdr), 
					.C_DATA(SpriteConfigData), .C_WR(SpriteConfigWR[28]), .P_DATA(P_Databus_ts),
					.P_WR(PixelWrite[28]), .P_ADDRESS(SpriteWriteAddress), 
					.PIXEL_OUT(SpritePixel), .PIXEL_OUT_E(PixelOut_E[28]), .GOT_PIXEL(GotPixel[28]), 
					.clk(clk), .NEW_FRAME(frameclk));

					
always @(posedge clk)
begin
	NumberOfpixels <= 10'd352;
	RGB_NEEDS_DATA <= {RGB_NEEDS_DATA[1:0], 1'b0};
	frameclk_c <= frameclk;
	
	if(frameclk != frameclk_c)
	begin
		SpritePixelCounter <= 0;
	end
	
	if(TestActive)
	begin
		R <= 0;
		G <= 0;
		B <= 0;
		//RAM_D_dir = 0;
			//	RAM_D_out = pixel[7:0];
	end
	
	if(VideoActive && TestActive)
	begin
		if(((line + 24) & 9'b000011110) == 0) //Horizontal lines
		begin
			R <= 255;
			G <= 255;
			B <= 255;
		end
		else if(((pixel + 16) & 10'b0000011110) == 0) //Vertical lines
		begin
			R <= 255;
			G <= 255;
			B <= 255;
		end

		if((line > 44) && (line < 69))
		begin
			if((pixel >= 49) && (pixel <= 304))
			begin
				R <= (pixel - 49);
				G <= 0;
				B <= 0;
			end
		end

		if((line > 108) && (line < 133))
		begin
			if((pixel >= 49) && (pixel <= 304))
			begin
				G <= (pixel - 49);
				R <= 0;
				B <= 0;
			end
		end
		
		if((line > 172) && (line < 197))
		begin
			if((pixel >= 49) && (pixel <= 304))
			begin
				B <= (pixel - 49);
				G <= 0;
				R <= 0;
			end
		end
	end
	else
	begin
	
		SpriteConfigWR <= 0;
	
		if(VideoActive)
		begin
			if(pixelclk)
			begin
			
				R <= Bufferedpixel;
				G <= Bufferedpixel;
				B <= Bufferedpixel;
			
				RGB_NEEDS_DATA[0] <= 1;
			end
		end
		else
		begin
			R <= 0;
			G <= 0;
			B <= 0;
			Bufferedpixel <= 0;
		end
		
		if(SPI_W)
		begin
			SPI_GOT_DATA <= 1;
		end
		
		case(State)
		8'h00:
		begin
			probe <= 0;
			if(!SpritePixelCounter)
			begin
				State <= 8'h30; //Time to update sprites!
			end
			else
			if(RGB_NEEDS_DATA[2]) //Get a new pixel, delayed 2 cycles to let the sprites work their magic
			begin //At the next clock cycle, adress will be put on the RAM address pins
				RAM_A <= (((line + L1_Y_OFFSET) & 255) << 9) + ((pixel + L1_X_OFFSET) & 511) + 20'h60000;
				State <= 8'h20;
				RAM_OE <= 0;
			
				PixelOut_E <= 0;
				
				if(GotPixel[0]) PixelOut_E[0] <= 1;
				else if(GotPixel[1]) PixelOut_E[1] <= 1;
				else if(GotPixel[2]) PixelOut_E[2] <= 1;
				else if(GotPixel[3]) PixelOut_E[3] <= 1;
				else if(GotPixel[4]) PixelOut_E[4] <= 1;
				else if(GotPixel[5]) PixelOut_E[5] <= 1;
				else if(GotPixel[6]) PixelOut_E[6] <= 1;
				else if(GotPixel[7]) PixelOut_E[7] <= 1;
				else if(GotPixel[8]) PixelOut_E[8] <= 1;
				else if(GotPixel[9]) PixelOut_E[9] <= 1;
				else if(GotPixel[10]) PixelOut_E[10] <= 1;
				else if(GotPixel[11]) PixelOut_E[11] <= 1;
				else if(GotPixel[12]) PixelOut_E[12] <= 1;
				else if(GotPixel[13]) PixelOut_E[13] <= 1;
				else if(GotPixel[14]) PixelOut_E[14] <= 1;
				else if(GotPixel[15]) PixelOut_E[15] <= 1;
				else if(GotPixel[16]) PixelOut_E[16] <= 1;
				else if(GotPixel[17]) PixelOut_E[17] <= 1;
				else if(GotPixel[18]) PixelOut_E[18] <= 1;
				else if(GotPixel[19]) PixelOut_E[19] <= 1;
				else if(GotPixel[20]) PixelOut_E[20] <= 1;
				else if(GotPixel[21]) PixelOut_E[21] <= 1;
				else if(GotPixel[22]) PixelOut_E[22] <= 1;
				else if(GotPixel[23]) PixelOut_E[23] <= 1;
				else if(GotPixel[24]) PixelOut_E[24] <= 1;
				else if(GotPixel[25]) PixelOut_E[25] <= 1;
				else if(GotPixel[26]) PixelOut_E[26] <= 1;
				else if(GotPixel[27]) PixelOut_E[27] <= 1;
				else if(GotPixel[28]) PixelOut_E[28] <= 1;
			end
			else if(SPI_GOT_DATA)  //Write the SPI byte
			begin
				SPI_GOT_DATA <= 0;
				if((SPI_A >= 20'h80000) && (SPI_A < 20'h80100))
				begin
					case(SPI_A[3:0])
					4'h0:
						L1_X_OFFSET[7:0] <= SPI_D;
					4'h1:
						L1_X_OFFSET[8] <= SPI_D[0];
					4'h2:
						L1_Y_OFFSET <= SPI_D;
					4'h3:
						L2_X_OFFSET[7:0] <= SPI_D;
					4'h4:
						L2_X_OFFSET[8] <= SPI_D[0];
					4'h5:
						L2_Y_OFFSET <= SPI_D;
					4'h6:
						L3_X_OFFSET[7:0] <= SPI_D;
					4'h7:
						L3_X_OFFSET[8] <= SPI_D[0];
					4'h8:
						L3_Y_OFFSET <= SPI_D;
					4'h9:
					begin
						L1_ACTIVE <= SPI_D[0];
						L2_ACTIVE <= SPI_D[1];
						L3_ACTIVE <= SPI_D[2];
					end
					4'hA:
						BG_COLOR <= SPI_D;
					endcase
					State <= 8'h00;
				end
				else if(SPI_A >= 20'h81000 && SPI_A < 20'h82000)
				begin
					if(SPI_A[3:0] == 2'b0011) //Sprite shape....
					begin
						SpriteShape[SPI_A[9:4]] <= SPI_D;
					end
					else
					begin					
						SpriteConfigAdr <= SPI_A[3:0];
						SpriteConfigData <= SPI_D;
						SpriteConfigWR[SPI_A[9:4]] <= 1;
					end		
				end
				else
				begin
					RAM_A <= SPI_A[18:0];
					RAM_OE <= 1;
					State <= 8'h10;
				end
			end
		end
		
		8'h10:
		begin
			RAM_D_dir = 0;
			RAM_D_out = SPI_D;
			RAM_WR = 0;
			State <= 8'h11;
		end
		8'h11:
		begin
			RAM_WR = 1;
			State <= 8'h12;
		end
		8'h12:
		begin
			RAM_D_dir = 1;
			RAM_OE <= 0;
			State <= 8'h00;
		end

		8'h20:  //Get pixel for RGB output
		begin //Now the first address in on the adress pins, but we need to wait another cycle for the data
				//But set the next address on the bus so we can use it after the current one. =)
				RAM_A <= (((line + L2_Y_OFFSET) & 255) << 9) + ((pixel + L2_X_OFFSET) & 511) + 20'h40000;
				State <= 8'h21;
		end
		
		8'h21:  //Get pixel for RGB output
		begin //Now the second address in on the adress pins.
				
			if((RAM_D != 8'h00) && (L1_ACTIVE))
			begin
				Bufferedpixel <= RAM_D;
				State <= 8'h00;
			end
			else if(GotPixel)
			begin
				Bufferedpixel <= SpritePixel;
				State <= 8'h00;
			end
			else
			begin
				RAM_A <= (((line + L3_Y_OFFSET) & 255) << 9) + ((pixel + L3_X_OFFSET) & 511) + 20'h20000;
				State <= 8'h22;
			end
		end
		8'h22:
		begin
			if((RAM_D != 8'h00) && (L2_ACTIVE))
			begin
				Bufferedpixel <= RAM_D;
				State <= 8'h00;
			end
			else
			begin
				State <= 8'h23;
			end
		end
		8'h23:
		begin
			if((RAM_D != 8'h00) && (L3_ACTIVE))
			begin
				Bufferedpixel <= RAM_D;
			end
			else
			begin
				Bufferedpixel <= BG_COLOR;
			end
			State <= 8'h00;
		end
		
		
		8'h30:
		//Update sprites. We do this at the start of every frame, before any videolines are painted.
		//Unfortunately we have to take care of SPI data as well. Otherwise this would be a walk
		//in the park. Now it becomes a little more complicated....
		//First we send an address to the RAM.
		begin
			RAM_A <= SpritePixelAddress;
			State <= 8'h31;
			SpritePixelCounter <= SpritePixelCounter + 1;
		end
		
		8'h31:
		//Now the first adress is at the RAM pins, but the RAM needs another cycle to bring us the data.
		//This does not stop us from sending another adress. =) It will be clocked to the RAM adress pins
		//at the same time as we read the first byte of data.
		begin
			RAM_A <= SpritePixelAddress;
			State <= 8'h32;
			SpritePixelCounter <= SpritePixelCounter + 1;
		end
		
		8'h32:
		//Now we have our first byte of data. Write it to the sprite! The data and address
		//buses are already connected so we only need to make a write signal to the correct sprite.
		begin
			probe <= 1;
			RAM_A <= SpritePixelAddress;
			State <= 8'h32;
			SpritePixelCounter <= SpritePixelCounter + 1;
			PixelWrite <= 0;
			PixelWrite[SpritePixelCounter_1[14:10]] <= 1;
			SpriteWriteAddress <= SpritePixelCounter_1[9:0];
			if(SPI_GOT_DATA)
			begin
				if((SPI_A >= 20'h80000) && (SPI_A < 20'h80100))
				begin
					SPI_GOT_DATA <= 0;
					case(SPI_A[3:0])
					4'h0:
						L1_X_OFFSET[7:0] <= SPI_D;
					4'h1:
						L1_X_OFFSET[8] <= SPI_D[0];
					4'h2:
						L1_Y_OFFSET <= SPI_D;
					4'h3:
						L2_X_OFFSET[7:0] <= SPI_D;
					4'h4:
						L2_X_OFFSET[8] <= SPI_D[0];
					4'h5:
						L2_Y_OFFSET <= SPI_D;
					4'h6:
						L3_X_OFFSET[7:0] <= SPI_D;
					4'h7:
						L3_X_OFFSET[8] <= SPI_D[0];
					4'h8:
						L3_Y_OFFSET <= SPI_D;
					4'h9:
					begin
						L1_ACTIVE <= SPI_D[0];
						L2_ACTIVE <= SPI_D[1];
						L3_ACTIVE <= SPI_D[2];
					end
					4'hA:
						BG_COLOR <= SPI_D;
					endcase
				end
				else if(SPI_A >= 20'h81000 && SPI_A < 20'h82000)
				begin
					SPI_GOT_DATA <= 0;
					if(SPI_A[3:0] == 2'b0011) //Sprite shape....
					begin
						SpriteShape[SPI_A[9:4]] <= SPI_D;
					end
					else
					begin					
						SpriteConfigAdr <= SPI_A[3:0];
						SpriteConfigData <= SPI_D;
						SpriteConfigWR[SPI_A[9:4]] <= 1;
					end		
				end
				else
				begin
					State <= 8'h33;
				end
			end
			else
			if(SpritePixelCounter >= 29695) State <= 8'h33;
		end
		
		8'h33:
		//We are either done with the sprite data, or SPI might be interrupting us. We have two more
		//bytes to read in the pipe, though.
		begin
			PixelWrite <= 0;
			PixelWrite[SpritePixelCounter_1[14:10]] <= 1;
			SpriteWriteAddress <= SpritePixelCounter_1[9:0];
			State <= 8'h34;
			if(SPI_GOT_DATA)
			begin
				RAM_A <= SPI_A[18:0];
				RAM_OE <= 1;
			end
		end
		
		8'h34:
		//Now read the last byte and then make the RAM data bus to outputs and write the data.
		begin
			PixelWrite <= 0;
			PixelWrite[SpritePixelCounter[14:10]] <= 1;
			SpriteWriteAddress <= SpritePixelCounter[9:0];
			if(SPI_GOT_DATA)
			begin
				State <= 8'h35;
				RAM_D_dir = 0;
				RAM_D_out = SPI_D;
				RAM_WR = 0;
			end
			else
			begin
				State <= 8'h00; //Done!
			end
		end
		8'h35:
		//Not much we can do during this cycle. =(
		begin
			SPI_GOT_DATA <= 0;
			RAM_WR = 1;
			State <= 8'h36;
		end
		
		8'h36:
		//Now write a new adress, enable RAM outputs and jump back!
		begin
			RAM_OE <= 0;
			RAM_D_dir <= 1;
			RAM_A <= SpritePixelAddress;
			SpritePixelCounter <= SpritePixelCounter + 1;
			State <= 8'h31;
		end
		
		default:
		begin
			State <= 8'h00;
			R <= 8'hFF;
			G <= 0;
			B <= 0;
		end
		endcase
	end
end

endmodule