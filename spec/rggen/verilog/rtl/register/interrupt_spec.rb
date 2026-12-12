# frozen_string_literal: true

RSpec.describe 'register/interrupt' do
  include_context 'clean-up builder'
  include_context 'verilog rtl common'

  before(:all) do
    RgGen.enable(:global, [:address_width, :enable_wide_register])
    RgGen.enable(:register_block, [:byte_size, :bus_width])
    RgGen.enable(:register_file, [:name, :offset_address, :size])
    RgGen.enable(:register, [:name, :offset_address, :size, :type, :interrupt])
    RgGen.enable(:bit_field, [:name, :bit_assignment, :type, :initial_value, :reference])
    RgGen.enable(:bit_field, :type, [:rw])
    RgGen.enable(:register_block, :verilog_top)
    RgGen.enable(:register_file, :verilog_top)
    RgGen.enable(:register, :verilog_top)
    RgGen.enable(:bit_field, :verilog_top)
  end

  context '割り込みが設定されている場合' do
    it '割り込み出力#*_interruptを持つ' do
      verilog_rtl = create_verilog_rtl do
        byte_size 256

        register do
          name 'register_0'
          interrupt irq: ['bit_field_0']
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_1'
          interrupt irq: ['bit_field_0'], halt: ['bit_field_1']
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
          bit_field { name 'bit_field_1'; bit_assignment lsb: 1, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_2'
          interrupt irq: ['bit_field_0']
          size [2]
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_3'
          interrupt irq: ['bit_field_0']
          size [2, 3]
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
        end

        register_file do
          name 'register_file_4'
          register_file do
            name 'register_file_0'
            register do
              name 'register_0'
              interrupt irq: ['bit_field_0']
              bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
            end
          end
        end

        register_file do
          name 'register_file_5'
          size [2, 2]
          register_file do
            name 'register_file_0'
            register do
              name 'register_0'
              size [2, 2]
              interrupt irq: ['bit_field_0']
              bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
            end
          end
        end
      end
      registers = verilog_rtl.registers

      expect(registers[0])
        .to have_port(
          :register_block, :irq_interrupt,
          name: 'o_register_0_irq', direction: :output, width: 1
        )
      expect(registers[1])
        .to have_port(
          :register_block, :irq_interrupt,
          name: 'o_register_1_irq', direction: :output, width: 1
        )
      expect(registers[1])
        .to have_port(
          :register_block, :halt_interrupt,
          name: 'o_register_1_halt', direction: :output, width: 1
        )
      expect(registers[2])
        .to have_port(
          :register_block, :irq_interrupt,
          name: 'o_register_2_irq', direction: :output, width: 1, array_size: [2]
        )
      expect(registers[3])
        .to have_port(
          :register_block, :irq_interrupt,
          name: 'o_register_3_irq', direction: :output, width: 1, array_size: [2, 3]
        )
      expect(registers[4])
        .to have_port(
          :register_block, :irq_interrupt,
          name: 'o_register_file_4_register_file_0_register_0_irq', direction: :output, width: 1
        )
      expect(registers[5])
        .to have_port(
          :register_block, :irq_interrupt,
          name: 'o_register_file_5_register_file_0_register_0_irq', direction: :output, width: 1, array_size: [2, 2, 2, 2]
        )
    end
  end

  describe '#generate_code' do
    it 'rggen_interruptをインスタンスするコードを生成する' do
      verilog_rtl = create_verilog_rtl do
        byte_size 256

        register do
          name 'register_0'
          interrupt irq: ['bit_field_0']
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_1'
          interrupt irq: ['bit_field_0'], halt: ['bit_field_1']
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
          bit_field { name 'bit_field_1'; bit_assignment lsb: 1, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_2'
          interrupt irq: ['bit_field_0', 'bit_field_1']
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
          bit_field { name 'bit_field_1'; bit_assignment lsb: 8, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_3'
          interrupt irq: ['bit_field_0', 'bit_field_1']
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1, sequence_size: 4, step: 8; type :rw; initial_value 0 }
          bit_field { name 'bit_field_1'; bit_assignment lsb: 4, width: 1, sequence_size: 4, step: 8; type :rw; initial_value 0 }
        end

        register do
          name 'register_4'
          interrupt irq: ['bit_field_0']
          size [4]
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
        end

        register do
          name 'register_5'
          interrupt irq: ['bit_field_0']
          size [2, 2]
          bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
        end

        register_file do
          name 'register_file_6'
          size [2, 2]
          register_file do
            name 'register_file_0'
            register do
              name 'register_0'
              size [2, 2]
              interrupt irq: ['bit_field_0']
              bit_field { name 'bit_field_0'; bit_assignment lsb: 0, width: 1; type :rw; initial_value 0 }
            end
          end
        end
      end
      registers = verilog_rtl.registers

      expect(registers[0]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000001)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_0_irq)
        );
      CODE

      expect(registers[1]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000001)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_1_irq)
        );
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000002)
        ) u_halt (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_1_halt)
        );
      CODE

      expect(registers[2]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000101)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_2_irq)
        );
      CODE

      expect(registers[3]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h11111111)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_3_irq)
        );
      CODE

      expect(registers[4]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000001)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_4_irq[1*(i)+:1])
        );
      CODE

      expect(registers[5]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000001)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_5_irq[1*(2*i+j)+:1])
        );
      CODE

      expect(registers[6]).to generate_code(:register, :top_down, <<~'CODE')
        rggen_interrupt #(
          .WIDTH        (32),
          .SOURCE_BITS  (32'h00000001)
        ) u_irq (
          .i_clk    (i_clk),
          .i_rst_n  (i_rst_n),
          .i_source (w_bit_field_value),
          .o_irq    (o_register_file_6_register_file_0_register_0_irq[1*(8*i+4*j+2*k+l)+:1])
        );
      CODE
    end
  end
end
