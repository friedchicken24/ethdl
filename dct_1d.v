module dct_1d (
    input wire clk,             
    input wire rst_n,           
    input wire start,           
    
    // Đầu vào: 8 pixel (9-bit signed để chứa giá trị từ -255 đến 255)
    input wire signed [8:0] p0, p1, p2, p3, p4, p5, p6, p7,
    
    // Đầu ra: 8 hệ số DCT (12-bit signed)
    output reg signed [11:0] out0, out1, out2, out3, out4, out5, out6, out7,
    output reg done             
);

 
    localparam signed [21:0] C4 = 22'sd181;
    localparam signed [21:0] C1 = 22'sd251;
    localparam signed [21:0] C3 = 22'sd212;
    localparam signed [21:0] C5 = 22'sd142;
    localparam signed [21:0] C7 = 22'sd49;

    // --------------------------------------------------------
    // 2. KHAI BÁO THANH GHI CHO PIPELINE TẦNG 1 (Cộng/Trừ)
    // Mở rộng lên 10-bit để không bị tràn số khi cộng 2 số 9-bit
    // --------------------------------------------------------
    reg signed [9:0] s0, s1, s2, s3;
    reg signed [9:0] d0, d1, d2, d3;
    reg valid_stage1; // Tín hiệu báo Tầng 1 đã có dữ liệu

    // --------------------------------------------------------
    // 3. LOGIC PIPELINE (Thực thi theo sườn lên của Xung nhịp)
    // --------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Nút Reset được bấm -> Xóa trắng mọi thứ về 0
            s0 <= 0; s1 <= 0; s2 <= 0; s3 <= 0;
            d0 <= 0; d1 <= 0; d2 <= 0; d3 <= 0;
            out0 <= 0; out1 <= 0; out2 <= 0; out3 <= 0;
            out4 <= 0; out5 <= 0; out6 <= 0; out7 <= 0;
            valid_stage1 <= 0;
            done <= 0;
        end 
        else begin
            // ==========================================
            // TẦNG 1 (STAGE 1): Tính các tầng Bướm (Butterfly)
            // ==========================================
            if (start) begin
                s0 <= p0 + p7;
                s1 <= p1 + p6;
                s2 <= p2 + p5;
                s3 <= p3 + p4;
                
                d0 <= p0 - p7;
                d1 <= p1 - p6;
                d2 <= p2 - p5;
                d3 <= p3 - p4;
                
                valid_stage1 <= 1; // Báo hiệu Tầng 1 tính xong
            end else begin
                valid_stage1 <= 0;
            end

            // ==========================================
            // TẦNG 2 (STAGE 2): Nhân Cosin, Cộng tổng và Dịch Bit
            // ==========================================
            if (valid_stage1) begin
                // Lưu ý: >>> 8 là phép dịch bit có dấu (Arithmetic Shift)
                // Nó chia cho 256 nhưng vẫn giữ nguyên dấu âm/dương
                
                // Tần số chẵn (Even)
                out0 <= (C4 * (s0 + s1 + s2 + s3)) >>> 8;
                out4 <= (C4 * (s0 - s1 - s2 + s3)) >>> 8;
                out2 <= (C3 * s0 + C5 * s1 - C5 * s2 - C3 * s3) >>> 8;
                out6 <= (C5 * s0 - C3 * s1 + C3 * s2 - C5 * s3) >>> 8;
                
                // Tần số lẻ (Odd)
                out1 <= (C1 * d0 + C3 * d1 + C5 * d2 + C7 * d3) >>> 8;
                out3 <= (C3 * d0 - C7 * d1 - C1 * d2 - C5 * d3) >>> 8;
                out5 <= (C5 * d0 - C1 * d1 + C7 * d2 + C3 * d3) >>> 8;
                out7 <= (C7 * d0 - C5 * d1 + C3 * d2 - C1 * d3) >>> 8;
                
                done <= 1; // Báo hiệu đã xuất kết quả ra Output
            end else begin
                done <= 0;
            end
        end
    end

endmodule