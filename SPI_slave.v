module SPI_slave(nCS, spi_clk, MOSI, MISO, Data_to_send, SPI_A, SPI_D, SPI_HAS_DATA, clk, probe);

output reg probe = 0;
input wire nCS, spi_clk, MOSI, clk;
output reg MISO;

output reg SPI_HAS_DATA = 1'b0;

input wire [7:0]Data_to_send;
output reg [19:0]SPI_A = 20'h00000;
output reg [7:0]SPI_D = 8'h00;

reg [11:0]ByteCounter = 12'h000;
reg [3:0]BitCounter = 4'h0;
reg [7:0]DataToSendBuffer = 0;
reg [2:0] SCKr;  always @(posedge clk) SCKr <= {SCKr[1:0], spi_clk};
wire SCK_risingedge = (SCKr[2:1]==2'b01);  // now we can detect SCK rising edges
wire SCK_fallingedge = (SCKr[2:1]==2'b10);  // and falling edges

reg [2:0] SSELr;  always @(posedge clk) SSELr <= {SSELr[1:0], nCS};
wire SSEL_active = ~SSELr[1];  // SSEL is active low
wire SSEL_startmessage = (SSELr[2:1]==2'b10);  // message starts at falling edge
wire SSEL_endmessage = (SSELr[2:1]==2'b01);  // message stops at rising edge

reg [1:0] MOSIr;  always @(posedge clk) MOSIr <= {MOSIr[0], MOSI};
wire MOSI_data = MOSIr[1];

reg [19:0]lADR = 20'h00000;
reg [7:0]lDATA = 8'h00;
reg [8:0]Wrap = 9'b000000000;
reg [9:0]WrapCounter = 10'b0000000000;
reg [7:0]recData = 8'h00;
reg DontWriteZeros = 1'b0;
reg [9:0]HighRAMBits = 10'd0;

wire [19:0]addr = lADR + (512 - Wrap) + 1;

always @(posedge clk)
begin
	SPI_HAS_DATA <= 0;
	
	if(SSEL_startmessage)
	begin
		lADR <= 20'h00000;
		lDATA <= 8'h00;
		WrapCounter <= 10'b0000000000;
		Wrap <= 9'b000000000;
		ByteCounter <= 12'h000;
		BitCounter <= 5'b00000;
		probe <= 1;
		MISO <= DataToSendBuffer[7];
	end
	else
	if(SCK_risingedge & SSEL_active)
	begin
		BitCounter <= BitCounter + 4'h1;
		recData <= {recData[6:0], MOSI_data};
		MISO <= DataToSendBuffer[6 - BitCounter];
		
	end
	else
	if(SCK_fallingedge & SSEL_active)
	begin
		
	end
	else
	begin
		DataToSendBuffer <= Data_to_send;
	end
	
	
	if(BitCounter >= 4'h8)
	begin
	probe <= ~probe;
		BitCounter <= 4'h0;
		ByteCounter <= ByteCounter + 12'h001;
		case(ByteCounter)
			12'h000:
				lADR[19:16] <= recData[3:0];
			12'h001:
				lADR[15:8] <= recData;
			12'h002:
			begin
				lADR[7:0] <= recData;
			end
			12'h003:
			begin
				Wrap[8] <= recData[0];
				DontWriteZeros <= recData[7];
				HighRAMBits <= lADR[18:9];
			end
			12'h004:
				Wrap[7:0] <= recData;
			default:
			begin
				lADR <= lADR + 1;
				WrapCounter <= WrapCounter + 1;
				if((Wrap != 0) && (Wrap == (WrapCounter + 1)))
				begin
					WrapCounter <= 0;
					lADR <= lADR + (512 - Wrap) + 1;
					HighRAMBits <= addr[18:9];
				end
				if(!DontWriteZeros || recData) SPI_HAS_DATA <= 1;
				SPI_D <= recData;
				SPI_A <= lADR;
				if(Wrap) SPI_A[18:9] <= HighRAMBits;
			end
		endcase
	end	
end

endmodule


module SPI_tb();

reg nCS = 1;
reg spi_clk = 0;
reg MOSI = 0;
wire MISO;
reg [7:0]Data_to_send = 0;
wire [19:0]ADR;
wire [7:0]DATA;
wire SPI_HAS_DATA;
reg clk = 0;
wire probe;

SPI_slave Ss(.nCS(nCS), .spi_clk(spi_clk), .MOSI(MOSI), .MISO(MISO), .Data_to_send(Data_to_send),
					.SPI_A(ADR), .SPI_D(DATA), .SPI_HAS_DATA(SPI_HAS_DATA), .clk(clk), .probe(probe));
					
					
					
					
always
begin
	#1 clk <= ~clk;
end

always
begin
	#5 nCS = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

//

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

//

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

//

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

//

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

//

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 1;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;
	
	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

	MOSI = 0;

	#5 spi_clk = 1;
	#5 spi_clk = 0;

//


end

endmodule
