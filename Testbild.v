module TestScreen(clk, VideoActive, line, pixel, R, G, B, NumberOfpixels, pixelclk, SPI_A, SPI_D, SPI_W, RAM_D, RAM_A, RAM_CS, RAM_OE, RAM_WR, TestActive, probe, frameclk, SOUND_PWM, Data_to_send, lineclock, CycleCounter);

output reg[7:0] Data_to_send;

output reg SOUND_PWM = 0;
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
input wire lineclock;
input wire[7:0] CycleCounter;


reg frameclk_c = 0;


//RAM signals
reg [7:0]RAM_D_out = 8'h00;
reg RAM_D_dir = 1;
inout [7:0]RAM_D;
assign  RAM_D = (RAM_D_dir) ? 8'bz : RAM_D_out;

output reg[18:0] RAM_A = 0;
output reg RAM_CS = 0;
output reg RAM_OE = 0;
output reg RAM_WR = 1;

//Resolution, pixels per line
output reg[9:0] NumberOfpixels = 10'd320;

input wire TestActive;

//Graphic layers data
reg[8:0] X_OFFSET[2:0];
reg[7:0] Y_OFFSET[2:0];

reg[8:0] X_TOPLEFT[2:0];
reg[7:0] Y_TOPLEFT[2:0];
reg[8:0] X_BOTTOMRIGHT[2:0];
reg[7:0] Y_BOTTOMRIGHT[2:0];

reg L_ACTIVE[2:0];// = 1;
reg FLIP = 0;

reg[8:0] X_OFFSET_[2:0];
reg[7:0] Y_OFFSET_[2:0];

reg[8:0] X_TOPLEFT_[2:0];
reg[7:0] Y_TOPLEFT_[2:0];
reg[8:0] X_BOTTOMRIGHT_[2:0];
reg[7:0] Y_BOTTOMRIGHT_[2:0];

reg L_ACTIVE_[2:0];// = 1;
reg FLIP_ = 0;


//Background color, default color 0
reg [7:0]BG_COLOR = 8'h00;

reg [7:0]BG_COLOR_ = 8'h00;

//Color table stuff
reg ColorRAM_W = 0;

wire [7:0]ColorPixel;
reg [3:0]ColorState = 0;

reg [7:0]Red = 0;
reg [7:0]Green = 0;
reg [7:0]Blue = 0;

reg [9:0]ColorRamReadAddress = 0;
reg [9:0]ColorRamWriteAddress = 0;
reg [7:0]ColorRamData = 0;

//Turns test image on or off
reg ShowTestImage = 1;

RAM_1024B	RAM (
	.clock ( clk ),
	.data ( ColorRamData ),
	.rdaddress ( ColorRamReadAddress ),
	.wraddress ( ColorRamWriteAddress ),
	.wren ( ColorRAM_W),
	.q ( ColorPixel )
	);

//Sound stuff
reg [10:0]SoundRamRead = 0;
reg [10:0]SoundRamWrite = 0;
reg WriteSound = 0;
reg [7:0]SoundCounter = 0;
wire [7:0]SoundData;

wire [10:0]SoundBytesLeft;
assign SoundBytesLeft = SoundRamWrite - SoundRamRead;

RAM_2048B	SoundRAM (
	.clock ( clk ),
	.data ( SPI_D ),
	.rdaddress ( SoundRamRead ),
	.wraddress ( SoundRamWrite ),
	.wren (WriteSound),
	.q ( SoundData )
	);

reg [7:0]SampleSpeed = 8'd7; //Default to 44kHz
reg [7:0]SampleSpeedCounter = 0;
	
always @(posedge clk)
begin
	if(SoundCounter >= SoundData)
	begin
		SOUND_PWM <= 1;
	end
	else
	begin
		SOUND_PWM <= 0;
	end
	
	if((SoundRamWrite != SoundRamRead) && (SoundCounter == 8'hFF))
	begin
		SampleSpeedCounter <= SampleSpeedCounter + 1;
		if(SampleSpeedCounter == SampleSpeed)
		begin
			SoundRamRead <= SoundRamRead + 1;
			SampleSpeedCounter <= 0;
		end
	end
	
	SoundCounter <= SoundCounter + 1;
	Data_to_send <= SoundBytesLeft[10:3];
end

always @(posedge clk)
begin
	WriteSound <= 0;
	if(SPI_W)
	begin
		if(SPI_A[19:12] == 8'h88)
		begin
			WriteSound <= 1;
			SoundRamWrite <= SoundRamWrite + 1;
		end
	end
end
	

reg NewPixelAvailable = 0;
reg[7:0] GeneratedPixel = 0;
	
always @(posedge clk)
begin

/*	
	if(VideoActive)
	begin
		R <= GeneratedPixel;
		G <= GeneratedPixel;
		B <= GeneratedPixel;
	end
*/

	case(ColorState)
	4'h0:
	begin	
		if(NewPixelAvailable)
		begin
			ColorState <= 4'h1;
		end
	end
	
	4'h1:
	begin
		ColorRamReadAddress <= {GeneratedPixel, 2'b10}; //Red
		ColorState <= 4'h2;
	end
	
	4'h2:
	begin
		ColorRamReadAddress <= {GeneratedPixel, 2'b01}; //Green
		ColorState <= 4'h3;
	end
	
	4'h3:
	begin
		ColorRamReadAddress <= {GeneratedPixel, 2'b00}; //Blue
		ColorState <= 4'h4;
	end
	4'h4:
	begin
		Red <= ColorPixel;
		ColorState <= 4'h5;
	end
	4'h5:
	begin
		Green <= ColorPixel;
		ColorState <= 4'h6;
	end
	4'h6:
	begin
		Blue <= ColorPixel;
		ColorState <= 4'h7;
	end
	4'h7:
	begin
			R <= Red;
			G <= Green;
			B <= Blue;
			ColorRamReadAddress <= 0;
			ColorState <= 4'h0;
	end
	default:
		ColorState <= 4'h0;
	endcase
	
	if(!VideoActive)
	begin
		R <= 0;
		G <= 0;
		B <= 0;
	end	
	
	if(VideoActive && (TestActive || ShowTestImage))
	begin
		R <= 0;
		G <= 0;
		B <= 0;
		if(((line + 24) & 9'b000011110) == 0) //Horizontal lines
		begin
			R <= 255;
			G <= 255;
			B <= 255;
		end
		else if(((pixel + 1) & 10'b0000011110) == 0) //Vertical lines
		begin
			R <= 255;
			G <= 255;
			B <= 255;
		end

		if((line > 44) && (line < 69))
		begin
			if((pixel >= 32) && (pixel <= 32 + 255))
			begin
				R <= (255 - (pixel - 32));
				G <= 0;
				B <= 0;
			end
		end

		if((line > 108) && (line < 133))
		begin
			if((pixel >= 32) && (pixel <= 32 + 255))
			begin
				G <= (255 - (pixel - 32));
				R <= 0;
				B <= 0;
			end
		end
		
		if((line > 172) && (line < 197))
		begin
			if((pixel >= 32) && (pixel <= 32 + 255))
			begin
				B <= (255 - (pixel - 32));
				G <= 0;
				R <= 0;
			end
		end
	end
end					

//The SPI and it's buffer

input wire[19:0] SPI_A;
input wire[7:0] SPI_D;
input wire SPI_W;

reg[8:0]SPI_Buffer_write_addr = 0;
reg[8:0]SPI_Buffer_read_addr = 0;
reg[8:0]SPI_Buffer_counter = 0;
reg SPI_Buffer_Write = 0;
wire[31:0] SPI_Buffer_Read_Data;

wire SPI_data_available;
assign SPI_data_available = (SPI_Buffer_write_addr != SPI_Buffer_read_addr);

wire[19:0]SPI_Buffer_rAddr;
wire[7:0]SPI_Buffer_rData;

assign SPI_Buffer_rAddr = SPI_Buffer_Read_Data[27:8];
assign SPI_Buffer_rData = SPI_Buffer_Read_Data[7:0];

SPI_buffer	SPI_buffer_inst (
	.clock ( clk ),
	.data ( {4'b0000, SPI_A, SPI_D} ),
	.rdaddress ( SPI_Buffer_read_addr ),
	.wraddress ( SPI_Buffer_write_addr ),
	.wren ( SPI_Buffer_Write ),
	.q ( SPI_Buffer_Read_Data )
	);	

	
//Take care of incoming data from SPI. Data for the SRAM is put in a buffer,
//other data is written directly.
reg WriterReset = 1;
reg RAMDelay = 0;

always @(posedge clk)		
begin
	SPI_Buffer_Write <= 0;
	ColorRAM_W <= 0;
	WriteSprite_ <= 0;

	if(RAMDelay)
	begin
		SPI_Buffer_write_addr <= SPI_Buffer_counter;
		RAMDelay <= 0;
	end
	
	if(WriterReset)
	begin
		WriterReset <= 0;
		X_OFFSET_[0] <= 0;
		X_OFFSET_[1] <= 0;
		X_OFFSET_[2] <= 0;
		Y_OFFSET_[0] <= 0;
		Y_OFFSET_[1] <= 0;
		Y_OFFSET_[2] <= 0;
		X_TOPLEFT_[0] <= 0;
		X_TOPLEFT_[1] <= 0;
		X_TOPLEFT_[2] <= 0;
		Y_TOPLEFT_[0] <= 0;
		Y_TOPLEFT_[1] <= 0;
		Y_TOPLEFT_[2] <= 0;
		X_BOTTOMRIGHT_[0] <= 320;
		X_BOTTOMRIGHT_[1] <= 320;
		X_BOTTOMRIGHT_[2] <= 320;
		Y_BOTTOMRIGHT_[0] <= 240;
		Y_BOTTOMRIGHT_[1] <= 240;
		Y_BOTTOMRIGHT_[2] <= 240;
		L_ACTIVE_[0] <= 1;
		L_ACTIVE_[1] <= 1;
		L_ACTIVE_[2] <= 1;
	end
	
	if(SPI_W)
	begin
		if(!SPI_A[19]) //Write to RAM?
		begin
			SPI_Buffer_Write <= 1;
			SPI_Buffer_counter <= SPI_Buffer_counter + 1;
			RAMDelay <= 1;
			//SPI_Buffer_write_addr <= SPI_Buffer_counter;
		end
		else
		begin
			if(SPI_A[19:12] == 8'h80) //Color RAM 80000 - 803FF
			begin
				ColorRamWriteAddress <= SPI_A[9:0];
				ColorRamData <= SPI_D;
				ColorRAM_W <= 1;
			end
			
			if(SPI_A[19:12] == 8'h81) //Sprite control RAM 81000 - 817FF
			begin
				case(SPI_A[2:0])
					3'b000:
						begin
							W_SpritePosX[8:1] <= SPI_D;
						end
					3'b001:
						begin
							W_SpritePosX[0] <= SPI_D[7];
							W_SpritePosY[8:2] <= SPI_D[6:0];
						end
					3'b010:
						begin
							W_SpritePosY[1:0] <= SPI_D[7:6];
							W_Visible <= SPI_D[5];
							W_Wx[8:4] <= SPI_D[4:0];
						end
					3'b011:
						begin
							W_Wx[3:0] <= SPI_D[7:4];
							W_Wy[7:4] <= SPI_D[3:0];
						end
					3'b100:
						begin
							W_Wy[3:0] <= SPI_D[7:4];
							W_WX[8:5] <= SPI_D[3:0];
						end
					3'b101:
						begin
							W_WX[4:0] <= SPI_D[7:3];
							W_WY[7:5] <= SPI_D[2:0];
						end
					3'b110:
						begin
							W_WY[4:0] <= SPI_D[7:3];
							W_Shape[8:6] <= SPI_D[2:0];
						end
					3'b111:
						begin
							W_Shape[5:0] <= SPI_D[7:2];
							W_Layer <= SPI_D[1:0];
							SpriteSelect <= SPI_A[10:3];
							WriteSprite_ <= 1;
						end
				endcase
				
			end
			
			if(SPI_A[19:12] == 8'h82) //Layer settings 0x82000 - 8201C
			begin
				case(SPI_A[7:0])
					8'h00: X_OFFSET_[0][8] <= SPI_D[0];
					8'h01: X_OFFSET_[0][7:0] <= SPI_D;
					8'h02: Y_OFFSET_[0] <= SPI_D;
					8'h03: X_OFFSET_[1][8] <= SPI_D[0];
					8'h04: X_OFFSET_[1][7:0] <= SPI_D;
					8'h05: Y_OFFSET_[1] <= SPI_D;
					8'h06: X_OFFSET_[2][8] <= SPI_D[0];
					8'h07: X_OFFSET_[2][7:0] <= SPI_D;
					8'h08: Y_OFFSET_[2] <= SPI_D;
					8'h09: X_TOPLEFT_[0][8] <= SPI_D[0];
					8'h0A: X_TOPLEFT_[0][7:0] <= SPI_D;
					8'h0B: Y_TOPLEFT_[0] <= SPI_D;
					8'h0C: X_BOTTOMRIGHT_[0][8] <= SPI_D[0];
					8'h0D: X_BOTTOMRIGHT_[0][7:0] <= SPI_D;
					8'h0E: Y_BOTTOMRIGHT_[0] <= SPI_D;
					8'h0F: X_TOPLEFT_[1][8] <= SPI_D[0];
					8'h10: X_TOPLEFT_[1][7:0] <= SPI_D;
					8'h11: Y_TOPLEFT_[1] <= SPI_D;
					8'h12: X_BOTTOMRIGHT_[1][8] <= SPI_D[0];
					8'h13: X_BOTTOMRIGHT_[1][7:0] <= SPI_D;
					8'h14: Y_BOTTOMRIGHT_[1] <= SPI_D;
					8'h15: X_TOPLEFT_[2][8] <= SPI_D[0];
					8'h16: X_TOPLEFT_[2][7:0] <= SPI_D;
					8'h17: Y_TOPLEFT_[2] <= SPI_D;
					8'h18: X_BOTTOMRIGHT_[2][8] <= SPI_D[0];
					8'h19: X_BOTTOMRIGHT_[2][7:0] <= SPI_D;
					8'h1A: Y_BOTTOMRIGHT_[2] <= SPI_D;
					8'h1B: BG_COLOR_ <= SPI_D;
					8'h1C:
						begin
							L_ACTIVE_[0] <= SPI_D[0];
							L_ACTIVE_[1] <= SPI_D[1];
							L_ACTIVE_[2] <= SPI_D[2];
							ShowTestImage <= SPI_D[3];
							FLIP_ <= SPI_D[4];
						end
				endcase
			end
		end
	end
end


//Sprite control RAM
reg[7:0] SpriteSelect = 0;
reg[8:0] W_SpritePosX = 0;
reg[8:0] W_SpritePosY = 0;
reg W_Visible = 0;
reg[8:0] W_Wx = 0; //Visible window, top left
reg[8:0] W_WX = 0; //Visible window, bottom right
reg[7:0] W_Wy = 0;
reg[7:0] W_WY = 0;
reg[8:0] W_Shape = 0;
reg[1:0] W_Layer = 0;

wire[8:0] R_SpritePosX;
wire[8:0] R_SpritePosY;
wire R_Visible;
wire[8:0] R_Wx; //Visible window, top left
wire[8:0] R_WX; //Visible window, bottom right
wire[7:0] R_Wy;
wire[7:0] R_WY;
wire[8:0] R_Shape;
wire[1:0] R_Layer;

reg WriteSprite = 0;
wire[63:0] SpriteDataOut;
reg[7:0] SpriteSelect_R = 0;

assign R_SpritePosX = SpriteDataOut[63:55];
assign R_SpritePosY = SpriteDataOut[54:46];
assign R_Visible = SpriteDataOut[45];
assign R_Wx = SpriteDataOut[44:36];
assign R_Wy = SpriteDataOut[35:28];
assign R_WX = SpriteDataOut[27:19];
assign R_WY = SpriteDataOut[18:11];
assign R_Shape = SpriteDataOut[10:2];
assign R_Layer = SpriteDataOut[1:0];

reg[7:0]SpriteWriteAdr = 0;
reg WriteSprite_ = 0;
wire[63:0]SpriteDataOut_;
reg[7:0] SpriteSelect_R_ = 0;

Sprite_RAM	Sprite_RAM_inst (
	.clock ( clk ),
	.data ( SpriteDataOut_ ),
	.rdaddress ( SpriteSelect_R ),
	.wraddress ( SpriteWriteAdr ),
	.wren ( WriteSprite ),
	.q ( SpriteDataOut )
	);

Sprite_RAM	Sprite_RAM_buffer (
	.clock ( clk ),
	.data ( {W_SpritePosX, W_SpritePosY, W_Visible, W_Wx, W_Wy, W_WX, W_WY, W_Shape, W_Layer} ),
	.rdaddress ( SpriteSelect_R_ ),
	.wraddress ( SpriteSelect ),
	.wren ( WriteSprite_ ),
	.q ( SpriteDataOut_ )
	);

//Renderer

wire[7:0] RenderLine;
//assign RenderLine = line + 1;
assign RenderLine = CycleCounter - 9;
wire RenderRAM_select;
assign RenderRAM_select = RenderLine[0];
wire VideoRAM_select;
assign VideoRAM_select = line[0];

reg[7:0]LBRam_data[1:0];//_even = 0;
//reg[7:0]LBRam_data_odd = 0;
reg[8:0]LBRam_rdAddress[1:0];
//reg[8:0]LBRam_rdAddress_odd = 0;
reg[8:0]LBRam_wrAddress[1:0];
//reg[8:0]LBRam_wrAddress_odd = 0;
reg LBRam_Write[1:0];//_even = 0;
//reg LBRam_Write_odd = 0;
wire[7:0]LBRam_dataout_even;
wire[7:0]LBRam_dataout_odd;

LineBuffer_RAM	LineBuffer_RAM_Even (
	.clock ( clk ),
	.data ( LBRam_data[0] ),
	.rdaddress ( LBRam_rdAddress[0] ),
	.wraddress ( LBRam_wrAddress[0] ),
	.wren ( LBRam_Write[0] ),
	.q ( LBRam_dataout_even )
	);

LineBuffer_RAM	LineBuffer_RAM_Odd (
	.clock ( clk ),
	.data ( LBRam_data[1] ),
	.rdaddress ( LBRam_rdAddress[1] ),
	.wraddress ( LBRam_wrAddress[1] ),
	.wren ( LBRam_Write[1] ),
	.q ( LBRam_dataout_odd )
	);

wire[7:0]LBRam_dataout_VideoProducer;

assign LBRam_dataout_VideoProducer = (VideoRAM_select == 0) ? LBRam_dataout_even : LBRam_dataout_odd;

always @(posedge clk)
begin

	LBRam_rdAddress[VideoRAM_select] <= pixel;
	
	if(VideoActive && pixelclk)
	begin
		GeneratedPixel <= LBRam_dataout_VideoProducer;
		NewPixelAvailable <= 1;
	end
end

reg[7:0] NoOfSprites = 0;
reg[7:0] SpriteCounter = 0;
reg[7:0] SpriteList_in = 0;
reg SpriteList_W = 0;
wire[7:0] SpriteList_out;

SpriteList_RAM	SpriteList_RAM_inst (
	.address ( NoOfSprites ),
	.clock ( clk ),
	.data ( SpriteList_in ),
	.wren ( SpriteList_W ),
	.q ( SpriteList_out )
	);

reg[7:0] RendererState = 0;
reg[3:0] WriteToRAMState = 0;
reg[3:0] FillBackgroundState = 0;
reg[8:0] FillCounter = 0;
reg[3:0] RenderLayerState = 8'hFF;
reg[1:0] Layer = 0;
reg[1:0] SpriteLayer = 0;
reg[3:0] CreateSpriteListState = 0;
reg[3:0] RenderSpritesState = 0;

reg[8:0] RCounter = 0;
reg[7:0] RSCounter = 0;
reg[7:0] RBuffer;
reg[7:0] SpriteLineCounter;

wire[8:0] SpriteLine;
assign SpriteLine = {1'b0,RenderLine} - R_SpritePosY;

reg[3:0]CopySpriteState = 0;

always @(posedge clk)
begin
	WriteSprite <= 0;
		//The CopySprite state machine
	case(CopySpriteState)
		4'h1:
			begin
				SpriteSelect_R_ <= 0;
				SpriteWriteAdr <= 0;
				
				CopySpriteState <= 4'h3;
			end
			
		4'h2:
			begin
				CopySpriteState <= 4'h3;
				//SpriteList_in <= SpriteSelect_R;
				SpriteSelect_R_ <= SpriteSelect_R_ + 1;
			end
		
		4'h3:
			begin
				WriteSprite <= 1;
				SpriteWriteAdr <= SpriteSelect_R_;
				CopySpriteState <= 4'h2;
				
				if(SpriteSelect_R_ == 8'hFF)
				begin
					CopySpriteState <= 4'h0;
				end
			end
	endcase
			


	case(RenderSpritesState)
		4'h1:
			begin
			
				LBRam_Write[RenderRAM_select] <= 0;
			
				if(NoOfSprites)
				begin
					NoOfSprites <= NoOfSprites - 1;
					RenderSpritesState <= 4'h2;
					RAM_D_dir <= 1;
				end
				else RenderSpritesState <= 4'h0;
			end
		4'h2:
			begin
				RAM_OE <= 0;
				RAM_WR <= 1;
				RenderSpritesState <= 4'h3;
			end

		4'h3:
			begin
				SpriteSelect_R <= SpriteList_out;
				RenderSpritesState <= 4'h4;
			end
		
		4'h4:
			begin
				RenderSpritesState <= 4'h5;
			end
		
		4'h5:
			begin
				RAM_A <= {R_Shape, SpriteLine[4:0], 5'b00000};
				RenderSpritesState <= 4'h6;
				SpriteLineCounter <= 0;
			end
		4'h6:
			begin
				RAM_A <= RAM_A + 1;
				RenderSpritesState <= 4'h7;
			end
		4'h7:
			begin
				RAM_A <= RAM_A + 1;
				LBRam_data[RenderRAM_select] <= RAM_D;
				LBRam_wrAddress[RenderRAM_select] <= R_SpritePosX + SpriteLineCounter;
				
				if(RAM_D && 
					(R_SpritePosX + SpriteLineCounter >= R_Wx) &&
					(R_SpritePosX + SpriteLineCounter <= R_WX))LBRam_Write[RenderRAM_select] <= 1;
				else LBRam_Write[RenderRAM_select] <= 0;
				
				SpriteLineCounter <= SpriteLineCounter + 1;
				if(SpriteLineCounter == 31)
				begin
					RenderSpritesState <= 4'h1;
				end
			end
	endcase

	SpriteList_W <= 0;
	//The CreateSpriteList state machine
	case(CreateSpriteListState)
		4'h1:
			begin
				NoOfSprites <= 0;
				SpriteCounter <= 0;
				CreateSpriteListState <= 4'h2;
				SpriteSelect_R <= 0;
			end
			
		4'h2:
			begin
				CreateSpriteListState <= 4'h4;
				//SpriteList_in <= SpriteSelect_R;
				SpriteSelect_R <= SpriteSelect_R + 1;
			end
		
		4'h4:
			begin
				if(R_Visible && SpriteLine < 32 && RenderLine >= R_Wy && RenderLine <= R_WY && R_Layer == SpriteLayer)
				begin
					SpriteList_W <= 1;
					NoOfSprites <= SpriteCounter;
					SpriteCounter <= SpriteCounter + 1;
				end
				SpriteSelect_R <= SpriteSelect_R + 1;
				SpriteList_in <= SpriteSelect_R - 1;
				//CreateSpriteListState <= 4'h2;
				if(SpriteSelect_R == 8'h00)
				begin
					CreateSpriteListState <= 4'h0;
					NoOfSprites <= SpriteCounter;
				end
			end
	endcase
			
	
	//The Write-to-RAM state machine
	case(WriteToRAMState)
		4'h1:
			begin
				if(SPI_data_available)
				begin
					RAM_CS <= 0;
					RAM_OE <= 1; //Prepare for writing
					
					WriteToRAMState <= 4'h02;
				end
				else WriteToRAMState <= 4'h00;
			end
		4'h2:
			begin
				RAM_D_dir <= 0;
				WriteToRAMState <= 4'h03;
			end
		4'h3:
			begin
				if(SPI_data_available) //Something in the buffer?
				begin
					RAM_A <= SPI_Buffer_rAddr[18:0];
					RAM_D_out <= SPI_Buffer_rData;
					WriteToRAMState <= 4'h05;
				end
				else //No, nothing more in the buffer.
				begin
					WriteToRAMState <= 4'h4;
					RAM_D_dir <= 1; //Disable data outputs
				end
			end
		4'h4:
			begin
				RAM_OE <= 0;
				WriteToRAMState <= 4'h0;
			end
		4'h5:
			begin
				RAM_WR <= 0;
				WriteToRAMState <= 4'h6;
				SPI_Buffer_read_addr <= SPI_Buffer_read_addr + 1;
			end
		4'h6:
			begin
				RAM_WR <= 1;
				WriteToRAMState <= 4'h3;
			end
	endcase
	
	case(FillBackgroundState)
		4'h1:
			begin
				FillCounter <= 0;
				FillBackgroundState <= 4'h2;
			end
		4'h2:
			begin
				LBRam_data[RenderRAM_select] <= BG_COLOR;
				LBRam_wrAddress[RenderRAM_select] <= FillCounter;
				LBRam_Write[RenderRAM_select] <= 1;
				FillCounter <= FillCounter + 1;
				if(FillCounter == 320)
				begin
					LBRam_Write[RenderRAM_select] <= 0;
					FillBackgroundState <= 8'h0;
					FillCounter <= 0;
				end
			end
	endcase

	case(RenderLayerState)
		4'h1:
			begin
				RCounter <= X_TOPLEFT[Layer - 1];
				if(L_ACTIVE[Layer - 1] && RenderLine >= Y_TOPLEFT[Layer - 1] && RenderLine <= Y_BOTTOMRIGHT[Layer - 1]) RenderLayerState <= 4'h2;
				else RenderLayerState <= 4'h0;
			end
		4'h2: //Draw layer
			begin
				RAM_A <= {2'b00 - Layer, (RenderLine + Y_OFFSET[Layer - 1]), (RCounter + X_OFFSET[Layer - 1])};
				RenderLayerState <= 4'h3;
				RCounter <= RCounter + 1;
			end
		4'h3: //Here the first adress has landed on the RAM, but no result is back yet. Put the next address in the pipe...
			begin
				RAM_A <= {2'b00 - Layer, (RenderLine + Y_OFFSET[Layer - 1]), (RCounter + X_OFFSET[Layer - 1])};
				RenderLayerState <= 4'h4;
				RCounter <= RCounter + 1;
			end
		4'h4: //First data is back!
			begin
				RAM_A <= {2'b00 - Layer, (RenderLine + Y_OFFSET[Layer - 1]), (RCounter + X_OFFSET[Layer - 1])};
				RCounter <= RCounter + 1;
				
				if(RAM_D)
				begin
					LBRam_data[RenderRAM_select] <= RAM_D;
					LBRam_wrAddress[RenderRAM_select] <= RCounter - 2;
					LBRam_Write[RenderRAM_select] <= 1;
				end
				else
				begin
					LBRam_Write[RenderRAM_select] <= 0;
				end
				
				if(RCounter > X_BOTTOMRIGHT[Layer - 1])
				begin
					RCounter <= 0;
					RenderLayerState <= 4'h0;
					LBRam_Write[RenderRAM_select] <= 0;
				end
			end
	endcase
	//The main state machine
	case(RendererState)
		8'hFF:
			begin			
				RendererState <= 8'h00;
			end
		8'h00: //Wait for line to finish...
			begin
				if(lineclock)
				begin
					if(CycleCounter == 8)
					begin
						X_OFFSET[0] <= X_OFFSET_[0];
						X_OFFSET[1] <= X_OFFSET_[1];
						X_OFFSET[2] <= X_OFFSET_[2];
						Y_OFFSET[0] <= Y_OFFSET_[0];
						Y_OFFSET[1] <= Y_OFFSET_[1];
						Y_OFFSET[2] <= Y_OFFSET_[2];
						X_TOPLEFT[0] <= X_TOPLEFT_[0];
						X_TOPLEFT[1] <= X_TOPLEFT_[1];
						X_TOPLEFT[2] <= X_TOPLEFT_[2];
						Y_TOPLEFT[0] <= Y_TOPLEFT_[0];
						Y_TOPLEFT[1] <= Y_TOPLEFT_[1];
						Y_TOPLEFT[2] <= Y_TOPLEFT_[2];
						X_BOTTOMRIGHT[0] <= X_BOTTOMRIGHT_[0];
						X_BOTTOMRIGHT[1] <= X_BOTTOMRIGHT_[1];
						X_BOTTOMRIGHT[2] <= X_BOTTOMRIGHT_[2];
						Y_BOTTOMRIGHT[0] <= Y_BOTTOMRIGHT_[0];
						Y_BOTTOMRIGHT[1] <= Y_BOTTOMRIGHT_[1];
						Y_BOTTOMRIGHT[2] <= Y_BOTTOMRIGHT_[2];
						L_ACTIVE[0] <= L_ACTIVE_[0];
						L_ACTIVE[1] <= L_ACTIVE_[1];
						L_ACTIVE[2] <= L_ACTIVE_[2];
						BG_COLOR <= BG_COLOR_;
						CopySpriteState <= 1;
					end			
				
					WriteToRAMState <= 1; //Start the WriteToRam state machine
					if(CycleCounter > 8)
					begin
						RendererState <= 1; //New line!
						FillBackgroundState <= 1; //Start fill background state machine
						SpriteLayer <= 3;
						CreateSpriteListState <= 1;
					end
				end
			end
			
		
		8'h01:
			begin
				if(!WriteToRAMState && !FillBackgroundState && !CreateSpriteListState) // Are these done?
				begin
					RenderSpritesState <= 1; 
					RendererState <= 8'h02;
				end
			end
	
		8'h02:
			begin
				if(!RenderSpritesState)
				begin
					Layer <= 3;
					RendererState <= 8'h03;
					RenderLayerState <= 1;
					
					SpriteLayer <= 2;
					CreateSpriteListState <= 1;
				end
			end

		8'h03:
			begin
				if(!CreateSpriteListState && !RenderLayerState)
				begin
					RenderSpritesState <= 1; 
					RendererState <= 8'h04;
				end
			end
			
		8'h04:
			begin
				if(!RenderSpritesState)
				begin
					Layer <= 2;
					RendererState <= 8'h05;
					RenderLayerState <= 1;
					
					SpriteLayer <= 1;
					CreateSpriteListState <= 1;
				end
			end
			
		8'h05:
			begin
				if(!CreateSpriteListState && !RenderLayerState)
				begin
					RenderSpritesState <= 1; 
					RendererState <= 8'h06;
				end
			end	

		8'h06:
			begin
				if(!RenderSpritesState)
				begin
					Layer <= 1;
					RendererState <= 8'h07;
					RenderLayerState <= 1;
					
					SpriteLayer <= 0;
					CreateSpriteListState <= 1;
				end
			end

		8'h07:
			begin
				if(!CreateSpriteListState && !RenderLayerState)
				begin
					RenderSpritesState <= 1; 
					RendererState <= 8'h08;
				end
			end	
		
		8'h08:
			begin
				if(!RenderSpritesState)
				begin
					RendererState	<= 8'h00;
				end
			end
	endcase
end




endmodule