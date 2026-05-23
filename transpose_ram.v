module transpose_ram (
    input wire clk,
    input wire rst_n,
    
    // Tín hiệu điều khiển
    input wire write_en,       
    input wire read_en,        
    input wire [2:0] wr_addr,  
    input wire [2:0] rd_addr,  
    
    // 8 Dữ liệu đầu vào (Lấy từ ngõ ra của khối 1D-DCT thứ nhất - 12-bit)
    input wire signed [11:0] in0, in1, in2, in3, in4, in5, in6, in7,
    
    // 8 Dữ liệu đầu ra (Bơm vào khối 1D-DCT thứ hai - 12-bit)
    output reg signed [11:0] out0, out1, out2, out3, out4, out5, out6, out7
);

    
    reg signed [11:0] memory [0:7][0:7];
    
    integer i, j; // Biến dùng cho vòng lặp reset

    // --------------------------------------------------------
    // LOGIC GHI (WRITE) VÀ ĐỌC (READ)
    // --------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Xóa sạch bộ nhớ khi có reset
            for (i = 0; i < 8; i = i + 1) begin
                for (j = 0; j < 8; j = j + 1) begin
                    memory[i][j] <= 12'd0;
                end
            end
            out0 <= 0; out1 <= 0; out2 <= 0; out3 <= 0;
            out4 <= 0; out5 <= 0; out6 <= 0; out7 <= 0;
        end 
        else begin
            // 1. QUÁ TRÌNH GHI (Ghi theo HÀNG NGANG)
            if (write_en) begin
                // Lưu 8 số đầu vào vào đúng địa chỉ hàng (wr_addr)
                memory[wr_addr][0] <= in0;
                memory[wr_addr][1] <= in1;
                memory[wr_addr][2] <= in2;
                memory[wr_addr][3] <= in3;
                memory[wr_addr][4] <= in4;
                memory[wr_addr][5] <= in5;
                memory[wr_addr][6] <= in6;
                memory[wr_addr][7] <= in7;
            end

            // 2. QUÁ TRÌNH ĐỌC 
            if (read_en) begin
                // Lấy 8 số ở cùng 1 cột 
                out0 <= memory[0][rd_addr];
                out1 <= memory[1][rd_addr];
                out2 <= memory[2][rd_addr];
                out3 <= memory[3][rd_addr];
                out4 <= memory[4][rd_addr];
                out5 <= memory[5][rd_addr];
                out6 <= memory[6][rd_addr];
                out7 <= memory[7][rd_addr];
            end
        end
    end

endmodule