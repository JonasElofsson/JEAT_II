module SyncGenerator(clk, sync, NrOfPixels, pixel, line, videoActive);

input wire clk;
output reg sync = 1;
input wire [9:0]NrOfPixels;
output reg[9:0]pixel = 10'b00000000;
output reg[8:0]line = 9'b000000000;
output reg videoActive = 0;

reg[7:0]State = 8'd0;	//0 - 

reg[9:0]CycleCounter = 10'd0;

reg[16:0]Counter = 17'd0; 
//We have 100MHz input... We need to divide this by 10 to get a resolution of 0.1uS

always @(posedge clk)
begin

	Counter <= Counter + 17'd1;
	State <= State;
	CycleCounter <= CycleCounter;
	sync <= sync;
	pixel <= pixel;
	line <= line;
	
	case(State)
	8'd0:
	begin
		if(Counter < 17'd2300) sync <= 0;
		else if (Counter < 17'd32000) sync <= 1;
		else if (Counter < 17'd34300) sync <= 0;
		else if (Counter < 17'd64000) sync <= 1;
		else
		begin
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
	
	8'd1:
	begin
		if(Counter < 17'd27300) sync <= 0;
		else if (Counter < 17'd32000) sync <= 1;
		else if (Counter < 17'd59300) sync <= 0;
		else if (Counter < 17'd64000) sync <= 1;
		else
		begin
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
	
	8'd2:
	begin
		if(Counter < 17'd2300) sync <= 0;
		else if (Counter < 17'd32000) sync <= 1;
		else if (Counter < 17'd34300) sync <= 0;
		else if (Counter < 17'd64000) sync <= 1;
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
	
	default:
	begin
		//Here we are stuck!
	end
	endcase
end

endmodule
