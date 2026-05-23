`timescale 1ns / 1ps

module tb_dct_1d_file_io();

    // 1. KHAI B�O BI?N
    reg clk;
    reg rst_n;
    reg start;
    reg signed [8:0] p0, p1, p2, p3, p4, p5, p6, p7;
    
    wire signed [11:0] out0, out1, out2, out3, out4, out5, out6, out7;
    wire done;

    
    dct_1d uut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .p0(p0), .p1(p1), .p2(p2), .p3(p3),
        .p4(p4), .p5(p5), .p6(p6), .p7(p7),
        .out0(out0), .out1(out1), .out2(out2), .out3(out3),
        .out4(out4), .out5(out5), .out6(out6), .out7(out7),
        .done(done)
    );

    // 3. T?O XUNG CLOCK (R?t quan tr?ng, thi?u m?ch kh�ng ch?y)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // Chu k? 10ns
    end

    // 4. BI?N D�NG CHO FILE I/O
    integer file_in, file_out, scan_file;
    integer i;
    reg [8:0] pixel_array [0:4095]; 

    // 5. TI?N H�NH ??C FILE V� M� PH?NG
    initial begin
        // B?t bu?c ph?i c� ???ng d?n tuy?t ??i cho c? ??c v� Ghi
        file_in  = $fopen("C:/HDL_ET/image_in.txt", "r");
        file_out = $fopen("C:/HDL_ET/image_out_1d_dct.txt", "w");
        
        if (file_in == 0) begin
            $display("LOI NGHIEP TRONG: Khong tim thay file image_in.txt");
            $finish;
        end
        
        // H�t 4096 d�ng v�o m?ng
        for (i = 0; i < 4096; i = i + 1) begin
            scan_file = $fscanf(file_in, "%d\n", pixel_array[i]);
        end
        $fclose(file_in);
        
        // Kh?i ??ng m?ch
        rst_n = 0; start = 0;
        p0=0; p1=0; p2=0; p3=0; p4=0; p5=0; p6=0; p7=0;
        #20 rst_n = 1;
        
        // B?m 4096 pixel v�o m?ch, m?i l?n 8 pixel
        for (i = 0; i < 4096; i = i + 8) begin
            @(posedge clk); // ??i s??n l�n c?a clock
            p0 = pixel_array[i];
            p1 = pixel_array[i+1];
            p2 = pixel_array[i+2];
            p3 = pixel_array[i+3];
            p4 = pixel_array[i+4];
            p5 = pixel_array[i+5];
            p6 = pixel_array[i+6];
            p7 = pixel_array[i+7];
            
            start = 1; // Ph�t l?nh m?i cho m?ch ch?y
            
            @(posedge clk);
            start = 0; 
            
            
            wait(done == 1);
            
            // L?p t?c ghi 8 k?t qu? ra file
            $fdisplay(file_out, "%d\n%d\n%d\n%d\n%d\n%d\n%d\n%d", 
                      out0, out1, out2, out3, out4, out5, out6, out7);
        end
        
        $fclose(file_out); // Nh? ?�ng file ?? Windows l?u v�o ? c?ng
        $display("MO PHONG HOAN TAT! HAY VAO C:/HDL_ET/ DE XEM FILE image_out.txt");
        
        #20;
        $finish;
    end

endmodule