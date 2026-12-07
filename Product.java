package in.mystore.product;
import jakarta.persistence.*;
import java.math.BigDecimal;
@Entity @Table(name="products")
public class Product {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 private String name; private String brand;
 @Column(columnDefinition="TEXT") private String description;
 @Column(name="image_url",length=1000) private String imageUrl;
 private BigDecimal price;
 @Column(name="sale_price") private BigDecimal salePrice;
 private Integer stock; private BigDecimal rating;
 @Column(name="active") private Boolean active;
 public Long getId(){return id;} public String getName(){return name;} public String getBrand(){return brand;}
 public String getDescription(){return description;} public String getImageUrl(){return imageUrl;}
 public BigDecimal getPrice(){return price;} public BigDecimal getSalePrice(){return salePrice;}
 public Integer getStock(){return stock;} public BigDecimal getRating(){return rating;}
 public void setName(String v){name=v;} public void setBrand(String v){brand=v;}
 public void setDescription(String v){description=v;} public void setImageUrl(String v){imageUrl=v;}
 public void setPrice(BigDecimal v){price=v;} public void setSalePrice(BigDecimal v){salePrice=v;}
 public void setStock(Integer v){stock=v;} public void setRating(BigDecimal v){rating=v;}
}
