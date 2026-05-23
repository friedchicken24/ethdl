module dct_2d_top (
    input wire clk,
    input wire rst_n,
   
    input wire start_row,      
    input wire [2:0] row_addr, 
    input wire signed [8:0] p0, p1, p2, p3, p4, p5, p6, p7,
    
   
    input wire start_col,      
    input wire [2:0] col_addr, 
    
    output wire signed [15:0] dct_out0, dct_out1, dct_out2, dct_out3, 
    output wire signed [15:0] dct_out4, dct_out5, dct_out6, dct_out7,
    output wire col_done       // Báo hiệu đã tính xong 1 cột
);

    wire signed [11:0] row_out0, row_out1, row_out2, row_out3;
    wire signed [11:0] row_out4, row_out5, row_out6, row_out7;
    wire row_done;
    
    wire signed [11:0] ram_out0, ram_out1, ram_out2, ram_out3;
    wire signed [11:0] ram_out4, ram_out5, ram_out6, ram_out7;

 
    reg [2:0] row_addr_delay1;
    reg [2:0] row_addr_delay2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            row_addr_delay1 <= 0;
            row_addr_delay2 <= 0;
        end else begin
            row_addr_delay1 <= row_addr;
            row_addr_delay2 <= row_addr_delay1;
        end
    end

 
    // Khối 1: Tính 1D-DCT theo hàng ngang
    dct_1d u_dct_row (
        .clk(clk), .rst_n(rst_n), .start(start_row),
        .p0(p0), .p1(p1), .p2(p2), .p3(p3),
        .p4(p4), .p5(p5), .p6(p6), .p7(p7),
        .out0(row_out0), .out1(row_out1), .out2(row_out2), .out3(row_out3),
        .out4(row_out4), .out5(row_out5), .out6(row_out6), .out7(row_out7),
        .done(row_done)
    );

    // Khối 2: RAM Chuyển vị
    transpose_ram u_ram (
        .clk(clk), .rst_n(rst_n),
        .write_en(row_done),          
        .wr_addr(row_addr_delay2),    
        .read_en(start_col),          
        .rd_addr(col_addr),           
        .in0(row_out0), .in1(row_out1), .in2(row_out2), .in3(row_out3),
        .in4(row_out4), .in5(row_out5), .in6(row_out6), .in7(row_out7),
        .out0(ram_out0), .out1(ram_out1), .out2(ram_out2), .out3(ram_out3),
        .out4(ram_out4), .out5(ram_out5), .out6(ram_out6), .out7(ram_out7)
    );

    // Khối 3: Tính 1D-DCT theo cột dọc
    dct_1d_col u_dct_col (
        .clk(clk), .rst_n(rst_n), .start(start_col),
        .p0(ram_out0), .p1(ram_out1), .p2(ram_out2), .p3(ram_out3),
        .p4(ram_out4), .p5(ram_out5), .p6(ram_out6), .p7(ram_out7),
        .out0(dct_out0), .out1(dct_out1), .out2(dct_out2), .out3(dct_out3),
        .out4(dct_out4), .out5(dct_out5), .out6(dct_out6), .out7(dct_out7),
        .done(col_done)
    );

endmodule