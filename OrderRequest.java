package in.mystore.order;
import jakarta.validation.constraints.*;
import java.util.List;
public record OrderRequest(@NotBlank String customerName,@NotBlank String phone,
 @NotBlank String address,@NotBlank String paymentMethod,@NotEmpty List<Item> items) {
 public record Item(@NotNull Long productId,@Min(1) int quantity) {}
}
