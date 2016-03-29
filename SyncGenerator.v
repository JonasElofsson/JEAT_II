module SyncGenerator(clk, sync, NrOfPixels, pixel, line, videoActive, pixelclk, frameclock, lineclock, CycleCounter);

input wire clk;
output reg sync = 1;
input wire [9:0]NrOfPixels;
output reg[9:0]pixel = 10'b00000000;
output reg[8:0]line = 9'b000000000;
output reg videoActive = 0;
output reg pixelclk = 0;
output reg frameclock = 0;
output reg lineclock = 0;

reg[7:0]State = 8'd0;	//0 - 

output reg[7:0]CycleCounter = 8'd0;

reg[16:0]Counter = 17'd0;

reg[15:0]PixelKeeper = 16'd0;
wire[15:0]PixelWrap;

assign PixelWrap = 24'd4608000 / NrOfPixels; //90Mhz, 50us * 1024 => 50*90*1024

always @(posedge clk)
begin

	lineclock <= 0;
	Counter <= Counter + 17'd1;
	State <= State;
	CycleCounter <= CycleCounter;
	sync <= sync;
	pixel <= pixel;
	line <= line;
	pixelclk <= 0;//pixelclk;

	if(Counter == 17'd980)
	begin
		lineclock <= 1;
	end

	
	case(State)
	8'd0: //First phase of vertical sync
	begin
/*		if(Counter == 17'd980)
		begin
			lineclock <= 1;
		end;
*/
		line <= 0;
		if(Counter < 17'd207) sync <= 0;
		else if (Counter < 17'd2880) sync <= 1;
		else if (Counter < 17'd3087) sync <= 0;
		else if (Counter < 17'd5760) sync <= 1;
		else
		begin
			//lineclock <= 1;
			if(CycleCounter >= 2)
			begin
				CycleCounter <= 10'd0;
				State <= 8'd1; //Move to next state
				Counter <= 17'd0;
			end
			else
			begin
				CycleCounter <= CycleCounter + 10'd1;
				Counter <= 17'd0;
			end
		end
	end
	
	8'd1: //Second pass of vertical sync
	begin
/*		if(Counter == 17'd980)
		begin
			lineclock <= 1;
		end;
	*/
		if(Counter < 17'd2457) sync <= 0;
		else if (Counter < 17'd2880) sync <= 1;
		else if (Counter < 17'd5337) sync <= 0;
		else if (Counter < 17'd5760) sync <= 1;
		else
		begin
			//lineclock <= 1;
			if(CycleCounter >= 2)
			begin
				CycleCounter <= 10'd0;
				State <= 8'd2; //Move to next state
				Counter <= 17'd0;
			end
			else
			begin
				CycleCounter <= CycleCounter + 10'd1;
				Counter <= 17'd0;
			end
		end
	end
	
	8'd2: //Third pass of vertical sync
	begin
/*		if(Counter == 17'd980)
		begin
			lineclock <= 1;
		end;
	*/			
		if(Counter < 17'd207) sync <= 0;
		else if (Counter < 17'd2880) sync <= 1;
		else if (Counter < 17'd3087) sync <= 0;
		else if (Counter < 17'd5760) sync <= 1;
		else
		begin
			if(CycleCounter >= 2)
			begin
				CycleCounter <= 10'd0;
				State <= 8'd3; //Move to next state
				Counter <= 17'd0;
			end
			else
			begin
				CycleCounter <= CycleCounter + 10'd1;
				Counter <= 17'd0;
			end
		end
	end
	
	8'd3: //This is a "real" video line
	begin
/*		if(Counter == 17'd980)
		begin
			lineclock <= 1;
		end;
*/
		if(Counter < 17'd423)
		begin
			sync <= 0;
			pixel <= 0;
			PixelKeeper <= 21'd0;
		end
		else if (Counter < 17'd980) sync <= 1;
		else if (Counter < 17'd5480) //Here is actual video
		begin
			if(CycleCounter >= 10)
			begin
				//pixelclk <= 0;
				if(Counter == 17'd980)
				begin
					lineclock <= 1;
				end;
				line <= CycleCounter - 10;
				videoActive <= 1;
				PixelKeeper <= PixelKeeper + 1024;
				if(PixelKeeper > PixelWrap)
				begin
					PixelKeeper <= PixelKeeper + 1024 - PixelWrap;
					pixel <= pixel + 10'd1;
					pixelclk <= 1;
				end
			end
		end
		else if (Counter < 17'd5760)
		begin
			videoActive <= 0;
		end
		else
		begin
			if(CycleCounter >= 250)
			begin
				CycleCounter <= 10'd0;
				State <= 8'd0; //Move to next state
				Counter <= 17'd0;
				line <= 0;
				frameclock <= ~frameclock;
			end
			else
			begin
				CycleCounter <= CycleCounter + 10'd1;
				Counter <= 17'd0;
			end
		end
	end

	
	default:
	begin
		//Here we are stuck!
	end
	endcase
end

endmodule

module SyncGenerator_tb();

reg clk = 0;
wire sync;
reg [9:0]NrOfPixels = 352;
wire[9:0]pixel;
wire[8:0]line;
wire videoActive;
wire pixelclk;

SyncGenerator SG(	.clk(clk), 
								.sync(sync), 
								.NrOfPixels(NrOfPixels), 
								.pixel(pixel), 
								.line(line), 
								.videoActive(videoActive),
								.pixelclk(pixelclk));

always
begin
	#5 clk = ~clk;
end

endmodule
