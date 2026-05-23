`timescale 1ns / 1ps

module tb_dct_2d_top();

    reg clk;
    reg rst_n;
    reg start;
    // 8 pixel đầu vào (để bơm từng hàng)
    reg signed [8:0] p0, p1, p2, p3, p4, p5, p6, p7;
    
    // 8 hệ số 2D-DCT đầu ra
    wire signed [11:0] out0, out1, out2, out3, out4, out5, out6, out7;
    wire done_2d; // Tín hiệu báo đã tính xong 2D

    // Gọi Top Module 2D của bạn ra
    dct_2d_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .p0(p0), .p1(p1), .p2(p2), .p3(p3), .p4(p4), .p5(p5), .p6(p6), .p7(p7),
        .out0(out0), .out1(out1), .out2(out2), .out3(out3), .out4(out4), .out5(out5), .out6(out6), .out7(out7),
        .done_2d(done_2d)
    );

    // Tạo xung Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // Chu kỳ 10ns
    end

    // Hàm (Task) để bơm 1 hàng nhanh gọn
    task feed_row;
        input signed [8:0] d0, d1, d2, d3, d4, d5, d6, d7;
        begin
            start = 1;
            p0 = d0; p1 = d1; p2 = d2; p3 = d3; p4 = d4; p5 = d5; p6 = d6; p7 = d7;
            #10; // Đợi 1 nhịp clock để ăn dữ liệu
        end
    endtask

    // Kịch bản Test 2D
    initial begin
        // Reset hệ thống
        rst_n = 0; start = 0;
        p0=0; p1=0; p2=0; p3=0; p4=0; p5=0; p6=0; p7=0;
        
        #20 rst_n = 1; // Nhả reset
        #10;
        
        // Bơm liên tục 8 hàng (Tạo thành ma trận 8x8)
        
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 0
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 1
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 2
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 3
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 4
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 5
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 6
        feed_row(120, 125, 130, 128, 110, 105, 100, 95); // Hàng 7
        
        start = 0; // Ngừng bơm
        
        // Chờ tín hiệu done_2d bật lên (nghĩa là dữ liệu đã đi qua Khối 1 -> RAM -> Khối 2)
        wait(done_2d == 1);
        
        $display("======= DA TINH XONG 2D-DCT =======");
        $display("He so DC (Goc tren cung ban trai) = %d", out0);
        
        #100 $finish;
    end

endmodule