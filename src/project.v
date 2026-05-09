  /*
  * Copyright (c) 2024 Uri Shaked
  * SPDX-License-Identifier: Apache-2.0
  */

  `default_nettype none

  module tt_um_sanity_bouncing_box(
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
  );
  
  localparam AL_COLOR = 6'b110100 ;
  localparam BG_COLOR = 6'b000000 ;
  localparam HRES = 640;
  // localparam VRES = 480;
  localparam CELL_WIDTH = 20 ;
  localparam CELL_HEIGHT = 20 ;
  localparam CANVAS_COLS = HRES/CELL_WIDTH; //32
  // localparam CANVAS_ROWS = VRES/CELL_HEIGHT; //24
  // localparam BUFFER_INIT = 32'h00010000; //24 
  localparam SPEED = 5'd2;
  
    // VGA signals
    wire hsync;
    wire vsync;
    wire [1:0] R;
    wire [1:0] G;
    wire [1:0] B;
    wire video_active;
    wire [9:0] pix_x;
    wire [9:0] pix_y;
    wire vmaxxed;
  
  
    // TinyVGA PMOD
    assign uo_out = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};
  
    // Unused outputs assigned to 0.
    assign uio_out = 0;
    assign uio_oe  = 0;
  
    // Suppress unused signals warning
    wire _unused_ok = &{ena, ui_in, uio_in};
  
    reg [4:0] counterv;
    // reg [5:0] counterh_inner;
    // reg [5:0] counterh_outer;
    reg [CANVAS_COLS-1:0] buffer;
    reg [CANVAS_COLS-1:0] buffer2;
    wire [CANVAS_COLS-1:0] next_buffer;

    wire nededge_video_active;
    // wire posedge_vsync;  


    wire [4:0] w_counterh_outer;
    // wire [4:0] offset_count;
    // wire [4:0] frames_count;
    wire w_counterh_inner_hit;
    wire w_posedge_vmaxxed;
    // wire w_offset_hit;

    neg_edge_detect video_active_edge (.clk(clk), .rst_n(rst_n), .signal(video_active), .detected_edge(nededge_video_active));
    pos_edge_detect vmaxxed_edge (.clk(clk), .rst_n(rst_n), .signal(vmaxxed), .detected_edge(w_posedge_vmaxxed));
    // pos_edge_detect vsync_edge (.clk(clk), .rst_n(rst_n), .signal(vsync), .detected_edge(posedge_vsync));




    counter_gen #(.MAXVAL(CELL_WIDTH))  hcountinner (.clk(clk),.rst_n(rst_n),.enable(video_active),.hit(w_counterh_inner_hit));
    counter_gen #(.MAXVAL(CANVAS_COLS)) hcountouter (.clk(clk),.rst_n(rst_n),.enable(w_counterh_inner_hit),.count(w_counterh_outer));
    // counter_gen #(.MAXVAL(CELL_WIDTH))  offsetcounter (.clk(clk),.rst_n(rst_n),.enable(posedge_vsync),.count(offset_count),.hit(w_offset_hit));
    // counter_gen #(.MAXVAL(20))  framecounter (.clk(clk),.rst_n(rst_n),.enable(w_posedge_vmaxxed),.count(frames_count));



    always @ (posedge clk) begin
      if(~rst_n) begin 
        counterv <= 5'd0;
        buffer   <= 32'h00010000;;
        buffer2  <= 32'd0;
      end
      else begin
        if(nededge_video_active) begin
          if((pix_y=={5'b0,SPEED})) buffer2 <= buffer;
          if(counterv ==CELL_HEIGHT-1) begin
            counterv <= 0;
            buffer <= next_buffer;

          end
          else begin
            counterv <= counterv +1; 
          end

        end
        else if ((pix_y==10'd480)&&(pix_x==0) ) begin
          // buffer <= BUFFER_INIT;
          buffer <= buffer2;
          counterv <= counterv + SPEED == 5'd20  ? 0 : counterv + SPEED; 
        end
      end
    end
  
    hvsync_generator hvsync_gen(
      .clk(clk),
      .reset(~rst_n),
      .hsync(hsync),
      .vsync(vsync),
      .display_on(video_active),
      .hpos(pix_x),
      .vpos(pix_y),
      .vmaxxed(vmaxxed)
    );
  
    automata_engine ae(
      .current_buffer(buffer),
      .next_buffer(next_buffer)
    );
  
  // initial begin
  //   // buffer = 32'haaaaaaaa;
  //   //  buffer = 32'h00010000;
  //   // counterv = 0;
  //   // counterh = 0;
  // end
    
  
    assign R = video_active ? (buffer[w_counterh_outer] ? AL_COLOR[5:4] : BG_COLOR[5:4]):2'b00 ;
    assign G = video_active ? (buffer[w_counterh_outer] ? AL_COLOR[3:2] : BG_COLOR[3:2]):2'b00 ;
    assign B = video_active ? (buffer[w_counterh_outer] ? AL_COLOR[1:0] : BG_COLOR[1:0]):2'b00 ;

  
    // Suppress unused signals warning
    wire _unused_ok_ = &{w_posedge_vmaxxed};
  
  endmodule
  
  
  module automata_engine #(
    parameter CANVAS_COLS =32
  ) (
    input [CANVAS_COLS-1:0]current_buffer,
    output reg [CANVAS_COLS-1:0]next_buffer
  );
  
  integer i;
  wire [CANVAS_COLS+2-1:0]padder_buffer = {1'b0,current_buffer,1'b0};
  
  always @(*) begin
  
    for(i=1;i<CANVAS_COLS+1;i++) begin
      case({padder_buffer[i-1],padder_buffer[i],padder_buffer[i+1]})
        3'b111: next_buffer[i-1] = 0;
        3'b110: next_buffer[i-1] = 0;
        3'b101: next_buffer[i-1] = 0;
        3'b100: next_buffer[i-1] = 1;
        3'b011: next_buffer[i-1] = 1;
        3'b010: next_buffer[i-1] = 1;
        3'b001: next_buffer[i-1] = 1;
        3'b000: next_buffer[i-1] = 0;
      endcase
    end
  
  end
  
  endmodule

  module counter_gen #(
    parameter WIDTH = 5,
    parameter [WIDTH-1:0] MAXVAL = 5'd20,
    parameter [WIDTH-1:0] RESETVAL = 0
  )(
    input clk,
    input rst_n,
    input enable,
    output reg [WIDTH-1:0] count,
    output hit
  );


  always @(posedge clk) begin
    if(~rst_n) count <=RESETVAL;
    else begin
      if(enable) begin
        if(count ==MAXVAL-1)begin
          count <= RESETVAL;
        end
        else
          count<= count + 1;

      end
    end
  end

  assign hit = count == MAXVAL-1 ? 1:0;

  endmodule

  module pos_edge_detect (
    input clk,
    input rst_n,
    input signal,
    output  detected_edge
  );

  reg past_signal;

  always @ (posedge clk) begin
    if(~rst_n) begin
      past_signal <=0;
    end
    else 
      past_signal <= signal;
  end

  assign detected_edge = ~past_signal & signal;

  endmodule

    module neg_edge_detect (
    input clk,
    input rst_n,
    input signal,
    output  detected_edge
  );

  reg past_signal;

  always @ (posedge clk) begin
    if(~rst_n) begin
      past_signal <=0;
    end
    else 
      past_signal <= signal;
  end

  assign detected_edge = past_signal & ~signal;

  endmodule