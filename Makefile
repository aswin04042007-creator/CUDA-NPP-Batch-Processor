CC := nvcc
CFLAGS := -std=c++14 -O3
LDFLAGS := -lnppicc -lnppig -lnppc -lcudart

TARGET := npp_processor
SRC := main.cu

all: $(TARGET)

$(TARGET): $(SRC)
	$(CC) $(CFLAGS) $(SRC) -o $(TARGET) $(LDFLAGS)

clean:
	rm -f $(TARGET)