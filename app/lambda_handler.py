from main import app
from mangum import Mangum

handler = Mangum(app, lifespan="off", api_gateway_base_path="/prod")
